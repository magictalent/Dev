import 'package:flutter/material.dart';
import 'package:therapistapp/state/authState.dart';
import 'package:therapistapp/state/subscriptionState.dart';
import 'package:therapistapp/ui/page/dashboard/funfactsSection.dart';
import 'package:therapistapp/ui/page/dashboard/membership.dart';
import 'package:therapistapp/ui/page/message/chatScreenPage.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:therapistapp/helper/utility.dart';
import 'package:therapistapp/widgets/topAppBar.dart';
import 'package:therapistapp/helper/dashboard_scroll_helper.dart';
import 'package:therapistapp/ui/page/dashboard/contactUsSection.dart';
import 'package:therapistapp/ui/page/dashboard/buttonBarSection.dart';
import 'package:therapistapp/ui/page/dashboard/carouselSection.dart';
import 'package:therapistapp/ui/page/dashboard/commonCardSection.dart';
import 'package:therapistapp/l10n/app_localizations.dart';

class Dashboard extends StatelessWidget {
  const Dashboard(
      {Key? key, required this.scaffoldKey, this.refreshIndicatorKey})
      : super(key: key);

  final GlobalKey<ScaffoldState> scaffoldKey;

  final GlobalKey<RefreshIndicatorState>? refreshIndicatorKey;

  Widget _floatingActionButton(BuildContext context) {
    return Builder(
      builder: (innerContext) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            margin: const EdgeInsets.only(bottom: 16, left: 24),
            height: 80,
            width: 300,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              gradient: LinearGradient(
                colors: [Colors.blue, Colors.lightBlueAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () {
                final authState =
                    Provider.of<AuthState>(context, listen: false);
                final subscriptionState =
                    Provider.of<SubscriptionState>(context, listen: false);
                final subscriptionModel = subscriptionState.subscriptionModel;

                if (!authState.isLoggedIn) return;

                // Check if user has reached their conversation limit
                final available =
                    subscriptionModel?.conversations_available ?? 0;
                final used = subscriptionModel?.conversations_used ?? 0;

                if ((authState.userModel?.freeEnded ?? true) ||
                    (available > 0 && used >= available)) {
                  Utility.customSnackBar(
                      context, AppLocalizations.of(context).upgrade_plan_desc);
                  return;
                }

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChatScreenPage(
                      onRequestUpgrade: () {
                        final dashboardState =
                            context.findAncestorStateOfType<DashboardState>();
                        dashboardState?.scrollToSubscriptionSection();
                      },
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(40),
                ),
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                foregroundColor: Colors.white,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.chat_rounded, color: Colors.white, size: 32),
                  SizedBox(width: 10),
                  Text(
                    AppLocalizations.of(innerContext).chat,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TopAppBar(
        scaffoldKey: scaffoldKey,
      ),
      floatingActionButton: _floatingActionButton(context),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SizedBox(
          height: context.height,
          width: context.width,
          child: _Dashboard(
            refreshIndicatorKey: refreshIndicatorKey,
            scaffoldKey: scaffoldKey,
          ),
        ),
      ),
    );
  }
}

class _Dashboard extends StatefulWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  final GlobalKey<RefreshIndicatorState>? refreshIndicatorKey;

  const _Dashboard(
      {Key? key, required this.scaffoldKey, this.refreshIndicatorKey})
      : super(key: key);
  @override
  State<StatefulWidget> createState() {
    return DashboardState();
  }
}

class DashboardState extends State<_Dashboard> {
  static bool shouldScrollToMembership = false;

  ScrollController slickController = ScrollController();
  final GlobalKey _readMoreKey = GlobalKey();
  final GlobalKey _funFactsKey = GlobalKey();
  final GlobalKey _subscriptionKey = GlobalKey();
  final GlobalKey _contactUsKey = GlobalKey();
  final GlobalKey _toolSectionkey = GlobalKey();
  final GlobalKey _proAiServiceKey = GlobalKey();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    slickController.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (DashboardScrollHelper.shouldScrollToMembership) {
        // Add a small delay to ensure all widgets are fully built
        Future.delayed(Duration(milliseconds: 500), () {
          if (mounted) {
            scrollToSubscriptionSection();
            DashboardScrollHelper.shouldScrollToMembership = false;
          }
        });
      }
    });
  }

  List<IconData> icons = [Icons.home, Icons.emoji_emotions, Icons.heart_broken];

  void scrollToSubscriptionSection() {
    if (_subscriptionKey.currentContext == null || !mounted) return;

    try {
      Scrollable.ensureVisible(
        _subscriptionKey.currentContext!,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    } catch (e) {
      // If scrolling fails for any reason, we can fallback to a simple approach
      print('Scrolling to subscription section failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, String>> carousels = [
      {
        'imgPath': 'assets/images/slider4.webp',
        'title': AppLocalizations.of(context).main_slider1_title,
        'value': AppLocalizations.of(context).main_slider1_desc,
      },
      {
        'imgPath': 'assets/images/slider5.webp',
        'title': AppLocalizations.of(context).main_slider2_title,
        'value': AppLocalizations.of(context).main_slider2_desc,
      },
      {
        'imgPath': 'assets/images/slider6.webp',
        'title': AppLocalizations.of(context).main_slider3_title,
        'value': AppLocalizations.of(context).main_slider3_desc,
      }
    ];

    return Consumer<AuthState>(
      builder: (context, state, child) {
        return CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Container(
                height: context.height - 50,
                color: Colors.white,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      //Carousel section
                      CarouselSection(
                        slickController: slickController,
                        carousels: carousels,
                      ),
                      //Button bar section
                      ButtonBarSection(
                        readMoreKey: _readMoreKey,
                        funFactsKey: _funFactsKey,
                        subscriptionKey: _subscriptionKey,
                        contactUsKey: _contactUsKey,
                      ),
                      CommonCardSection(readMoreKey: _readMoreKey),
                      // ToolSection(toolSectionkey: _toolSectionkey),
                      Funfactssection(funFactsKey: _funFactsKey),
                      // AdvancedAiSection(proAiServiceKey: _proAiServiceKey),
                      Membership(subscriptionKey: _subscriptionKey),
                      ContactUsSection(contactUsKey: _contactUsKey),
                      SizedBox(
                        height: 60,
                      ),
                    ],
                  ),
                ),
              ),
            )
          ],
        );
      },
    );
  }
}
