import 'package:flutter/material.dart';
import 'package:therapistapp/model/user.dart';
import 'package:therapistapp/state/authState.dart';
import 'package:therapistapp/ui/page/settings/widgets/headerWidget.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:therapistapp/widgets/customAppBar.dart';
import 'package:therapistapp/widgets/customWidgets.dart';
import 'package:provider/provider.dart';

import 'widgets/settingsRowWidget.dart';
import 'package:therapistapp/l10n/app_localizations.dart';

class SettingsAndPrivacyPage extends StatelessWidget {
  const SettingsAndPrivacyPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var user = Provider.of<AuthState>(context).userModel ?? UserModel();
    return Scaffold(
      backgroundColor: TheraBotColor.white,
      appBar: CustomAppBar(
        isBackButton: true,
        title: customTitleText(
          AppLocalizations.of(context).setting_privacy,
        ),
      ),
      body: ListView(
        children: <Widget>[
          HeaderWidget(user.userName),
          SettingRowWidget(
            AppLocalizations.of(context).account,
            navigateTo: 'AccountSettingsPage',
          ),
          const Divider(height: 0),
          // SettingRowWidget( AppLocalizations.of(context).notification,
          //     navigateTo: 'NotificationPage'),
          // HeaderWidget(
          //   AppLocalizations.of(context).general,
          //   secondHeader: true,
          // ),
          // SettingRowWidget(AppLocalizations.of(context).data_usage, navigateTo: 'DataUsagePage'),
          // SettingRowWidget(AppLocalizations.of(context).accessbility,
          //     navigateTo: 'AccessibilityPage'),
          // SettingRowWidget(AppLocalizations.of(context).proxy, navigateTo: "ProxyPage"),
          SettingRowWidget(
            AppLocalizations.of(context).about_therapist,
            navigateTo: "AboutPage",
          ),
          SettingRowWidget(
            null,
            showDivider: false,
            vPadding: 10,
            subtitle: AppLocalizations.of(context).setting_footer_message,
          )
        ],
      ),
    );
  }
}
