import 'package:flutter/material.dart';
import 'package:therapistapp/helper/utility.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:therapistapp/widgets/customWidgets.dart';
import 'package:therapistapp/widgets/url_text/customUrlText.dart';
import 'package:therapistapp/state/authState.dart';
import 'package:provider/provider.dart';

import 'package:therapistapp/l10n/app_localizations.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    Key? key,
  }) : super(key: key);

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  String? userId;
  bool isMyProfile = true;
  int pageIndex = 0;
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  void initState() {
    final state = Provider.of<AuthState>(context, listen: false);
    _tabController = TabController(length: 3, vsync: this);
    userId = state.userId;
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    return true;
  }

  Widget _textButton(
    BuildContext context,
    String count,
    String text,
    Function onPressed,
  ) {
    return InkWell(
      // onTap: () {
      //   onPressed();
      // },
      child: Row(
        children: <Widget>[
          customText(
            '$count ',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          customText(
            text,
            style: const TextStyle(color: AppColor.darkGrey, fontSize: 17),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AuthState>(context, listen: false);
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        key: scaffoldKey,
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              UrlText(
                text: AppLocalizations.of(context).profile,
                style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 20,
                    fontWeight: FontWeight.bold),
              ),
              Text(
                AppLocalizations.of(context).profile_subtitle,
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
              const SizedBox(height: 10),
              Container(
                padding: EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Row(
                      children: <Widget>[
                        Text(
                          '${state.userModel?.userName ?? ''}',
                          style: TextStyles.subtitleStyle
                              .copyWith(fontSize: 24, color: Colors.black87),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          (state.userModel?.isVerified ?? false)
                              ? AppLocalizations.of(context).verified
                              : AppLocalizations.of(context).not_verified,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(width: 3),
                        if (state.userModel?.isVerified ?? false)
                          customIcon(context,
                              icon: Icons.verified,
                              isTwitterIcon: true,
                              iconColor: AppColor.primary,
                              size: 13,
                              paddingIcon: 3)
                        else
                          customIcon(context,
                              icon: Icons.cancel,
                              isTwitterIcon: true,
                              iconColor: AppColor.darkGrey,
                              size: 13,
                              paddingIcon: 3),
                      ],
                    ),
                  ),
                  // SizedBox(height: 5),
                  // Divider(color: Colors.grey),
                  // SizedBox(height: 5),
                  // Padding(
                  //   padding: const EdgeInsets.symmetric(
                  //       horizontal: 10, vertical: 10),
                  //   child: customText(
                  //     state.userModel?.bio ?? "Hello, I'm new here!")
                  // ),
                  SizedBox(height: 5),
                  Divider(color: Colors.grey),
                  SizedBox(height: 5),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        customIcon(context,
                            icon: Icons.location_on,
                            size: 14,
                            isTwitterIcon: true,
                            paddingIcon: 5,
                            iconColor: AppColor.darkGrey),
                        const SizedBox(width: 10),
                        Expanded(
                          child: customText(
                            // user.location,
                            state.userModel?.location ?? 'Heaven',
                            style: const TextStyle(color: AppColor.darkGrey),
                          ),
                        )
                      ],
                    ),
                  ),
                  SizedBox(height: 5),
                  Divider(color: Colors.grey),
                  SizedBox(height: 5),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    child: Row(
                      children: <Widget>[
                        customIcon(context,
                            icon: Icons.calendar_today,
                            size: 14,
                            isTwitterIcon: true,
                            paddingIcon: 5,
                            iconColor: AppColor.darkGrey),
                        const SizedBox(width: 10),
                        customText(
                          Utility.getJoiningDate(DateTime(2024, 3, 4, 14, 30)
                              .toString()), //user.createdAt
                          style: const TextStyle(color: AppColor.darkGrey),
                        ),
                      ],
                    ),
                  ),
                  // SizedBox(height: 5),
                  // Divider(color: Colors.grey),
                  // SizedBox(height: 5),
                  // Container(
                  //   alignment: Alignment.center,
                  //   child: Row(
                  //     children: <Widget>[
                  //       const SizedBox(
                  //         width: 10,
                  //         height: 30,
                  //       ),
                  //       _textButton(
                  //           context,
                  //           state.userModel?.getFollower ?? '0',
                  //           AppLocalizations.of(context).followers,
                  //           () {}),
                  //       const SizedBox(width: 40),
                  //       _textButton(
                  //           context,
                  //           state.userModel?.getFollowing ?? '0',
                  //           AppLocalizations.of(context).following,
                  //           () {})
                  //     ],
                  //   ),
                  // ),
                ]),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class Choice {
  const Choice(
      {required this.title, required this.icon, this.isEnable = false});
  final bool isEnable;
  final IconData icon;
  final String title;
}

const List<Choice> choices = <Choice>[
  Choice(title: 'Share', icon: Icons.directions_car, isEnable: true),
  Choice(title: 'QR code', icon: Icons.directions_railway, isEnable: true),
  Choice(title: 'Draft', icon: Icons.directions_bike),
  Choice(title: 'View Lists', icon: Icons.directions_boat),
  Choice(title: 'View Moments', icon: Icons.directions_bus),
];
