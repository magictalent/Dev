import 'package:flutter/material.dart';
import 'package:therapistapp/ui/page/settings/widgets/settingsRowWidget.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:therapistapp/widgets/customAppBar.dart';
import 'package:therapistapp/widgets/customWidgets.dart';

import 'package:therapistapp/l10n/app_localizations.dart';

class ProxyPage extends StatelessWidget {
  const ProxyPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TheraBotColor.white,
      appBar: CustomAppBar(
        isBackButton: true,
        title: customTitleText(
          AppLocalizations.of(context).proxy,
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        children: <Widget>[
          SettingRowWidget(
            AppLocalizations.of(context).enable_http_proxy,
            showCheckBox: false,
            vPadding: 15,
            showDivider: true,
            subtitle: AppLocalizations.of(context).enable_http_proxy_subtitle,
          ),
          SettingRowWidget(
            AppLocalizations.of(context).proxy_host,
            subtitle: AppLocalizations.of(context).proxy_host_subtitle,
            showDivider: true,
          ),
          SettingRowWidget(
            AppLocalizations.of(context).proxy_port,
            subtitle: AppLocalizations.of(context).proxy_port_subtitle,
          ),
        ],
      ),
    );
  }
}
