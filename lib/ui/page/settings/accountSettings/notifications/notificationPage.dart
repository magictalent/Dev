import 'package:flutter/material.dart';
import 'package:therapistapp/model/user.dart';
import 'package:therapistapp/ui/page/settings/widgets/headerWidget.dart';
import 'package:therapistapp/ui/page/settings/widgets/settingsAppbar.dart';
import 'package:therapistapp/ui/page/settings/widgets/settingsRowWidget.dart';
import 'package:therapistapp/state/authState.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:provider/provider.dart';

import 'package:therapistapp/l10n/app_localizations.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var user = Provider.of<AuthState>(context).userModel ?? UserModel();
    return Scaffold(
      backgroundColor: TheraBotColor.white,
      appBar: SettingsAppBar(
        title: AppLocalizations.of(context).notification,
        subtitle: user.userName,
      ),
      body: ListView(
        children: <Widget>[
          HeaderWidget(AppLocalizations.of(context).filters),
          SettingRowWidget(
            AppLocalizations.of(context).quality_filter,
            showCheckBox: true,
            subtitle: AppLocalizations.of(context).quality_filter_subtitle,
          ),
          Divider(height: 0),
          SettingRowWidget(AppLocalizations.of(context).advanced_filter),
          SettingRowWidget(AppLocalizations.of(context).muted_word),
          HeaderWidget(
            AppLocalizations.of(context).preferences,
            secondHeader: true,
          ),
          SettingRowWidget(
            AppLocalizations.of(context).unread_notification_count,
            showCheckBox: false,
            subtitle:
                AppLocalizations.of(context).unread_notification_count_subtitle,
          ),
          SettingRowWidget(AppLocalizations.of(context).push_notifications),
          SettingRowWidget(AppLocalizations.of(context).sms_notifications),
          SettingRowWidget(
            AppLocalizations.of(context).email_notifications,
            subtitle: AppLocalizations.of(context).email_notifications_subtitle,
          ),
        ],
      ),
    );
  }
}
