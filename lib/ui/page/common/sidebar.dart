import 'package:flutter/material.dart';
import 'package:therapistapp/state/authState.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:therapistapp/widgets/customWidgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:therapistapp/l10n/app_localizations.dart';

class SidebarMenu extends StatefulWidget {
  const SidebarMenu({Key? key, this.scaffoldKey}) : super(key: key);

  final GlobalKey<ScaffoldState>? scaffoldKey;

  @override
  _SidebarMenuState createState() => _SidebarMenuState();
}

class _SidebarMenuState extends State<SidebarMenu> {
  Widget _menuHeader() {
    final state = context.watch<AuthState>();
    if (state.userModel == null) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 200, minHeight: 100),
        child: Center(
          child: Text(
            'Login to continue',
            style: TextStyles.onPrimaryTitleText,
          ),
        ),
      ).ripple(() {
        _logOut();
      });
    } else {
      return Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // Container(
            //   height: 56,
            //   width: 56,
            //   margin: const EdgeInsets.only(left: 17, top: 10),
            //   decoration: BoxDecoration(
            //     border: Border.all(color: Colors.white, width: 2),
            //     borderRadius: BorderRadius.circular(28),
            //     image: DecorationImage(
            //       image: customAdvanceNetworkImage(
            //         state.userModel!.profilePic ?? Constants.dummyProfilePic,
            //       ),
            //       fit: BoxFit.cover,
            //     ),
            //   ),
            // ),
            const SizedBox(height: 10),
            ListTile(
              title: Row(
                children: <Widget>[
                  Container(
                    margin: const EdgeInsets.only(top: 10),
                    child: Text(
                      state.userModel!.displayName ?? "",
                      style: TextStyles.onPrimaryTitleText
                          .copyWith(color: Colors.black, fontSize: 20),
                    ),
                  ),
                  const SizedBox(
                    width: 3,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }

  ListTile _menuListRowButton(String title,
      {Function? onPressed, IconData? icon, bool isEnable = false}) {
    return ListTile(
      onTap: () {
        if (onPressed != null) {
          onPressed();
        }
      },
      title: customText(
        title,
        style: TextStyle(
          fontSize: 20,
          color: isEnable ? AppColor.secondary : AppColor.lightGrey,
        ),
      ),
    );
  }

  Positioned _footer() {
    return Positioned(
      bottom: 0,
      right: 0,
      left: 0,
      child: Column(
        children: <Widget>[
          const Divider(height: 0),
          Row(
            children: <Widget>[
              const SizedBox(
                width: 10,
                height: 45,
              ),
              customIcon(context,
                  icon: Icons.lightbulb_outline,
                  isTwitterIcon: true,
                  size: 25,
                  iconColor: TheraBotColor.dodgeBlue),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: Image.asset(
                  "assets/images/qr.webp",
                  height: 25,
                ),
              ),
              const SizedBox(
                width: 0,
                height: 45,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> deleteToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('token');
  }

  void _logOut() {
    deleteToken().then((_) {
      Navigator.of(context).pushNamed('/SignIn');
    });
  }

  void _navigateTo(String path) {
    Navigator.pop(context);
    Navigator.of(context).pushNamed('/$path');
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Stack(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(bottom: 45),
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: <Widget>[
                  Container(
                    child: _menuHeader(),
                  ),
                  const Divider(),
                  _menuListRowButton(AppLocalizations.of(context).profile,
                      icon: Icons.person, isEnable: true, onPressed: () {
                    _navigateTo('ProfilePage');
                  }),
                  _menuListRowButton(
                      AppLocalizations.of(context).setting_privacy,
                      isEnable: true, onPressed: () {
                    _navigateTo('SettingsAndPrivacyPage');
                  }),
                  const Divider(),
                  _menuListRowButton(AppLocalizations.of(context).logout,
                      icon: null, onPressed: _logOut, isEnable: true),
                ],
              ),
            ),
            _footer()
          ],
        ),
      ),
    );
  }
}
