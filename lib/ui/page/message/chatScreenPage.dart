import 'package:flutter/material.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:therapistapp/helper/socket_manager.dart';
import 'package:therapistapp/state/authState.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:therapistapp/widgets/url_text/customUrlText.dart';
import 'package:provider/provider.dart';
import 'package:therapistapp/state/subscriptionState.dart';
import 'package:therapistapp/l10n/app_localizations.dart';
import 'package:therapistapp/state/languageState.dart';
import 'package:therapistapp/helper/utility.dart';
import 'package:therapistapp/helper/dashboard_scroll_helper.dart';
import 'package:therapistapp/widgets/dialog/freeLimitDialog.dart';
import 'package:therapistapp/widgets/typewriterText.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:therapistapp/ui/page/homePage.dart';

class ChatScreenPage extends StatefulWidget {
  final VoidCallback? onRequestUpgrade;
  final bool resetOnOpen;

  const ChatScreenPage(
      {Key? key, this.onRequestUpgrade, this.resetOnOpen = false})
      : super(key: key);

  @override
  _ChatScreenPageState createState() => _ChatScreenPageState();
}

class _ChatScreenPageState extends State<ChatScreenPage>
    with WidgetsBindingObserver {
  late TextEditingController messageController;
  late ScrollController _controller;
  late GlobalKey<ScaffoldState> _scaffoldKey;
  bool isAITyping = false;
  String? senderId;
  String? subType;
  List<Map<String, String>> messages = [];
  bool _isSocketInitialized = false;
  int latestMessageIndex = -1; // Initialize latestMessageIndex
  Set<int> animatedMessages = {};
  RewardedAd? _rewardedAd;
  bool _isRewardedAdReady = false;
  bool _isInitialized = false;
  int _bonusMessagesFromAds = 0; // Track bonus messages from watching ads
  int _localConversationsUsed = 0; // Track conversations used in this session
  int _adsWatchedToday = 0; // Track how many ads watched today
  static const int MAX_DAILY_ADS = 5; // Maximum ads per day
  String? _pendingMessage; // Store message that triggered limit dialog

  // Store references to avoid context issues
  AppLocalizations? _cachedLocalizations;
  SubscriptionState? _cachedSubscriptionState;
  LanguageState? _cachedLanguageState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _scaffoldKey = GlobalKey<ScaffoldState>();
    _controller = ScrollController();
    messageController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Cache context-dependent objects to avoid unsafe ancestor lookups
    _cachedLocalizations = AppLocalizations.of(context);
    _cachedSubscriptionState =
        Provider.of<SubscriptionState>(context, listen: false);
    _cachedLanguageState = Provider.of<LanguageState>(context, listen: false);

    if (!_isInitialized || widget.resetOnOpen) {
      _isInitialized = true;
      _resetChatSession();
    }
  }

  void _resetChatSession() {
    messages.clear();
    animatedMessages.clear();
    latestMessageIndex = -1;
    _isSocketInitialized = false;
    _bonusMessagesFromAds = 0; // Reset bonus messages on new session
    _localConversationsUsed = 0; // Reset local conversation count
    _loadDailyAdCount(); // Load today's ad count
    _initializeSocket();
    _loadRewardedAd();
    setState(() {});
  }

  // Load today's ad count from SharedPreferences
  Future<void> _loadDailyAdCount() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T')[0]; // YYYY-MM-DD
    final savedDate = prefs.getString('last_ad_date') ?? '';

    if (savedDate == today) {
      _adsWatchedToday = prefs.getInt('ads_watched_today') ?? 0;
    } else {
      // New day, reset counter
      _adsWatchedToday = 0;
      await prefs.setString('last_ad_date', today);
      await prefs.setInt('ads_watched_today', 0);
    }
  }

  // Save today's ad count to SharedPreferences
  Future<void> _saveDailyAdCount() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().split('T')[0];
    await prefs.setString('last_ad_date', today);
    await prefs.setInt('ads_watched_today', _adsWatchedToday);
  }

  // Calculate bonus messages based on ads watched today
  int _calculateBonusMessages() {
    if (_adsWatchedToday < 2) {
      return 3; // First 2 ads: Full experience
    } else if (_adsWatchedToday < 4) {
      return 2; // Next 2 ads: Slight pressure
    } else {
      return 1; // 5th+ ad: Strong pressure
    }
  }

  void _initializeSocket() async {
    if (_isSocketInitialized || !mounted) return;
    _isSocketInitialized = true;

    final state = Provider.of<AuthState>(context, listen: false);
    final languageState = Provider.of<LanguageState>(context, listen: false);
    final subscriptionState =
        Provider.of<SubscriptionState>(context, listen: false);

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token != null) {
      SocketManager().initializeSocket(token, languageState.isEnglish, (data) {
        if (!mounted) return;
        receiveAIMessage(data['response']);
        _scrollToBottom();
      });
    }

    senderId = state.userId;

    subscriptionState
        .getSubscriptionType(context, senderId!)
        .then((subscriptionType) {
      if (mounted) {
        setState(() {
          subType = subscriptionType;
        });
      }
    });
  }

  void receiveAIMessage(String message) {
    if (!mounted) return;

    message = message.replaceAll('*', ' ').replaceAll('"', '');

    setState(() {
      isAITyping = true;
    });

    Future.delayed(Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        messages.add({'message': message, 'sender': 'ai'});
        isAITyping = false;
      });

      // Store the latest message index to apply animation only to the newest AI message
      latestMessageIndex = messages.length - 1;

      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_controller.hasClients) {
        _controller.animateTo(
          _controller.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Check if widget is still mounted before accessing context
    if (!mounted) return;

    // Only handle socket if THIS screen is visible (current route)
    final isCurrent = ModalRoute.of(context)?.isCurrent ?? false;
    if (!isCurrent) return;

    if (state == AppLifecycleState.resumed) {
      if (!_isSocketInitialized) {
        _initializeSocket();
      }
    }
    // else if (state == AppLifecycleState.paused ||
    //     state == AppLifecycleState.detached) {
    //   _endChatSession();
    // }
  }

  void _endChatSession() {
    SocketManager().endSession();
    SocketManager().closeSocket();
    _isSocketInitialized = false; // Reset flag on session end
  }

  // Expire current subscription and mark freeEnded=true for basic users
  // This forces users to upgrade when they reach their limit
  Future<void> _updateActiveStatus() async {
    final authState = Provider.of<AuthState>(context, listen: false);
    final userId = authState.userId;
    final completer = Completer<void>();

    void onUpgraded(dynamic data) {
      completer.complete();
      SocketManager().removeOnSubscriptionUpgraded(onUpgraded);
    }

    SocketManager().setOnSubscriptionUpgraded(onUpgraded);
    SocketManager().emitUpgradeSubscription(userId: userId);

    // Wait for the backend confirmation
    await completer.future;
  }

  @override
  void dispose() {
    // Clean up in the correct order
    WidgetsBinding.instance.removeObserver(this);
    _endChatSession();

    // Dispose ad first to prevent any callbacks after widget disposal
    _rewardedAd?.dispose();
    _rewardedAd = null;
    _isRewardedAdReady = false;

    messageController.dispose();
    _controller.dispose();
    _isSocketInitialized = false;
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    _endChatSession();
    return true;
  }

  void submitMessage() async {
    if (messageController.text.isEmpty || !mounted) return;

    final subscriptionState = _cachedSubscriptionState ??
        Provider.of<SubscriptionState>(context, listen: false);
    final subscriptionModel = subscriptionState.subscriptionModel;

    // If subscription info is not loaded, you may want to fetch it here
    if (subscriptionModel == null) {
      if (mounted) {
        final localizations =
            _cachedLocalizations ?? AppLocalizations.of(context);
        Utility.customSnackBar(
            context, localizations.failed_to_load_subscription);
      }
      return;
    }

    final available = subscriptionModel.conversations_available ?? 0;
    final used = subscriptionModel.conversations_used ?? 0;
    final totalUsed = used +
        _localConversationsUsed; // Total used including this session    // Check if user has reached limit (accounting for bonus messages from ads)
    if (available > 0 && totalUsed >= available && _bonusMessagesFromAds <= 0) {
      // Store the message that triggered the limit
      _pendingMessage = messageController.text;

      // Show limit dialog immediately (don't expire subscription yet)
      // Subscription will only be expired if user clicks "Upgrade Plan"
      _showLimitDialog();
      messageController.clear();
      return;
    }

    // If allowed, send the message
    final languageState = _cachedLanguageState ??
        Provider.of<LanguageState>(context, listen: false);
    SocketManager()
        .sendMessage(messageController.text, languageState.isEnglish);

    if (mounted) {
      setState(() {
        messages.add({'sender': 'human', 'message': messageController.text});
        // Use bonus message if over limit, otherwise increment conversation count
        if (available > 0 &&
            totalUsed >= available &&
            _bonusMessagesFromAds > 0) {
          _bonusMessagesFromAds--; // Use bonus message
        } else {
          _localConversationsUsed++; // Count this conversation
          // Update the used count locally to reflect it immediately (like reference code)
          if (subscriptionModel.conversations_used != null) {
            subscriptionModel.conversations_used =
                subscriptionModel.conversations_used! + 1;
          }
        }
      });
      _scrollToBottom();
    }
    messageController.clear();
  }

  void _showLimitDialog() {
    if (!mounted) return;

    // Use cached references to avoid context issues after ad display
    final localizations = _cachedLocalizations ?? AppLocalizations.of(context);

    final dailyLimitMessage = localizations.daily_ad_limit_reached;
    final bonusMessages1 = localizations.bonus_messages_1;
    final bonusMessages2 = localizations.bonus_messages_2;
    final bonusMessages3 = localizations.bonus_messages_3;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => FreeLimitDialog(
        onWatchAd: () async {
          Navigator.of(dialogContext)
              .pop(); // Close dialog using dialog context

          // Now handle the logic in ChatScreenPage context
          await _handleWatchAdAction(dailyLimitMessage, bonusMessages1,
              bonusMessages2, bonusMessages3);
        },
        onSubscribe: () async {
          Navigator.of(dialogContext)
              .pop(); // Close dialog using dialog context

          // Now handle the logic in ChatScreenPage context
          await _handleSubscribeAction();
        },
      ),
    );
  }

  // Handle watch ad action with ChatScreenPage context
  Future<void> _handleWatchAdAction(
      String dailyLimitMessage,
      String bonusMessages1,
      String bonusMessages2,
      String bonusMessages3) async {
    // Check daily ad limit first
    if (_adsWatchedToday >= MAX_DAILY_ADS) {
      if (mounted) {
        Utility.customSnackBar(
          context, // Use ChatScreenPage context
          dailyLimitMessage,
          success: false,
        );
      }
      await Future.delayed(Duration(milliseconds: 3000));
      if (mounted) {
        _endChatSession();
        _navigateToUpgrade();
      }
      return;
    }

    bool adWatched = await _showRewardedAd();
    if (adWatched) {
      // Calculate bonus messages based on ads watched today
      int bonusMessages = _calculateBonusMessages();
      _adsWatchedToday++;
      await _saveDailyAdCount();

      if (mounted) {
        setState(() {
          _bonusMessagesFromAds += bonusMessages;
        });

        // Show success message first, before continuing conversation
        String message = bonusMessages == 3
            ? bonusMessages3
            : bonusMessages == 2
                ? bonusMessages2
                : bonusMessages1;

        Utility.customSnackBar(
          context, // Use ChatScreenPage context
          " $message", // Add emoji to make it more noticeable
          success: true,
        );

        // Add small delay to let user see the snackbar, then continue conversation
        await Future.delayed(Duration(milliseconds: 1500));

        // Continue with the pending message that triggered the limit
        _continueWithPendingMessage();
      }
    } else {
      // If ad failed, then proceed to upgrade
      if (mounted) {
        _endChatSession();
        _navigateToUpgrade();
      }
    }
  }

  // Handle subscribe action with ChatScreenPage context
  Future<void> _handleSubscribeAction() async {
    // Expire the current subscription when user chooses to upgrade
    // This tells the backend that their basic/free subscription has ended
    await _updateActiveStatus();

    _endChatSession();
    _navigateToUpgrade();
  }

  void _loadRewardedAd() {
    // Don't load ad if widget is not mounted
    if (!mounted) return;

    RewardedAd.load(
      adUnitId: 'ca-app-pub-3940256099942544/5224354917', // Test ID
      request: AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          if (mounted) {
            _rewardedAd = ad;
            _isRewardedAdReady = true;
          } else {
            // Dispose ad if widget is no longer mounted
            ad.dispose();
          }
        },
        onAdFailedToLoad: (error) {
          if (mounted) {
            _isRewardedAdReady = false;
            _rewardedAd = null;
          }
        },
      ),
    );
  }

  Future<bool> _showRewardedAd() async {
    // Use cached localization to avoid context issues
    final localizations = _cachedLocalizations ?? AppLocalizations.of(context);
    final adFailedMessage = localizations.ad_failed_to_load;

    if (_isRewardedAdReady && _rewardedAd != null) {
      final Completer<bool> adCompleter = Completer<bool>();

      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          // Only reload ad if widget is still mounted
          if (mounted) {
            _loadRewardedAd(); // Prepare next ad
          }
          // Complete with false if not already completed (user closed ad without reward)
          if (!adCompleter.isCompleted) {
            adCompleter.complete(false);
          }
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          // Only reload ad if widget is still mounted
          if (mounted) {
            _loadRewardedAd();
          }
          // Complete with false on error
          if (!adCompleter.isCompleted) {
            adCompleter.complete(false);
          }
        },
      );

      await _rewardedAd!.show(
        onUserEarnedReward: (AdWithoutView ad, RewardItem reward) {
          // Complete with true when user earns reward
          if (!adCompleter.isCompleted) {
            adCompleter.complete(true);
          }
        },
      );

      // Wait for the ad to be completed or dismissed
      return await adCompleter.future;
    } else {
      // Check if mounted before using context
      if (mounted) {
        Utility.customSnackBar(
          context,
          adFailedMessage,
        );
        _loadRewardedAd();
      }
      return false;
    }
  }

  void _navigateToUpgrade() {
    DashboardScrollHelper.shouldScrollToMembership = true;
    // Navigate back to Dashboard, preserving the proper navigation stack
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => HomePage(),
      ),
      (route) => false, // Clear all previous routes
    );
  }

  // Continue with the pending message after watching an ad successfully
  void _continueWithPendingMessage() {
    if (_pendingMessage == null || _pendingMessage!.isEmpty) return;

    final languageState = _cachedLanguageState ??
        Provider.of<LanguageState>(context, listen: false);

    // Send the pending message
    SocketManager().sendMessage(_pendingMessage!, languageState.isEnglish);

    if (mounted) {
      setState(() {
        // Add the message to the chat
        messages.add({'sender': 'human', 'message': _pendingMessage!});
        // Use a bonus message (we just watched an ad)
        _bonusMessagesFromAds--;
      });
      _scrollToBottom();
    }

    // Clear the pending message
    _pendingMessage = null;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              UrlText(
                text: AppLocalizations.of(context).chatting,
                style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
              Text(
                AppLocalizations.of(context).feel_free_chat,
                style: const TextStyle(color: AppColor.darkGrey, fontSize: 15),
              )
            ],
          ),
          iconTheme: const IconThemeData(color: Colors.blue),
          backgroundColor: Colors.white,
        ),
        body: SafeArea(
          child: Column(
            children: <Widget>[
              Expanded(
                child: Container(
                  alignment: Alignment.topRight,
                  margin: EdgeInsets.symmetric(vertical: 12),
                  child: _chatScreenBody(),
                ),
              ),
              _bottomEntryField(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chatScreenBody() {
    if (messages.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context).no_message_found,
          style:
              const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
        ),
      );
    }
    return ListView.builder(
      controller: _controller,
      shrinkWrap: true,
      physics: const BouncingScrollPhysics(),
      itemCount: messages.length,
      itemBuilder: (context, index) => chatMessage(messages[index], index),
    );
  }

  Widget chatMessage(Map<String, String> message, int index) {
    return _message(message['message'], message['sender'] == 'human', index);
  }

  Widget _message(String? message, bool myMessage, int index) {
    bool shouldAnimate =
        (index == latestMessageIndex) && !animatedMessages.contains(index);

    if (shouldAnimate) {
      // Mark this message as animated after it is first displayed
      animatedMessages.add(index);
    }

    return Column(
      crossAxisAlignment:
          myMessage ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            myMessage
                ? const SizedBox()
                : CircleAvatar(
                    backgroundColor: Colors.transparent,
                    backgroundImage:
                        AssetImage("assets/images/logo_therabot.webp"),
                  ),
            Expanded(
              child: Container(
                alignment:
                    myMessage ? Alignment.centerRight : Alignment.centerLeft,
                margin: EdgeInsets.only(
                  right: myMessage ? 10 : (context.width / 7),
                  top: 20,
                  left: myMessage ? (context.width / 7) : 10,
                ),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    borderRadius: getBorder(myMessage),
                    color: myMessage
                        ? TheraBotColor.dodgeBlue
                        : TheraBotColor.mystic,
                  ),
                  child: myMessage
                      ? Text(message ?? "",
                          style: const TextStyle(
                              fontSize: 14, color: Colors.white))
                      : shouldAnimate
                          ? TypewriterText(
                              text: message ?? "",
                              style: const TextStyle(
                                  fontSize: 14, color: Colors.black),
                            )
                          : Text(message ?? "",
                              style: const TextStyle(
                                  fontSize: 14, color: Colors.black)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  BorderRadius getBorder(bool myMessage) {
    return BorderRadius.only(
      topLeft: const Radius.circular(20),
      topRight: const Radius.circular(20),
      bottomRight:
          myMessage ? const Radius.circular(0) : const Radius.circular(20),
      bottomLeft:
          myMessage ? const Radius.circular(20) : const Radius.circular(0),
    );
  }

  Widget _bottomEntryField() {
    return Container(
      child: Column(
        children: <Widget>[
          const Divider(height: 1),
          TextField(
            controller: messageController,
            autofocus: true, // Ensure autofocus to focus when the screen loads
            onSubmitted: (val) => submitMessage(),
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
              hintText: AppLocalizations.of(context).start_with_message,
              suffixIcon: IconButton(
                  icon: const Icon(Icons.send), onPressed: submitMessage),
            ),
            // Ensure the cursor stays at the end after typing
            onChanged: (text) {
              setState(() {
                messageController.selection = TextSelection.fromPosition(
                    TextPosition(offset: text.length));
              });
            },
          ),
        ],
      ),
    );
  }
}
