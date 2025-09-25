import 'package:flutter/material.dart';
import 'package:therapistapp/ui/page/settings/widgets/headerWidget.dart';
import 'package:therapistapp/ui/page/settings/widgets/settingsRowWidget.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:therapistapp/widgets/customAppBar.dart';
import 'package:therapistapp/widgets/customWidgets.dart';
import 'package:therapistapp/widgets/newWidget/title_text.dart';

import 'package:therapistapp/l10n/app_localizations.dart';

class DataUsagePage extends StatelessWidget {
  const DataUsagePage({Key? key}) : super(key: key);

  void openBottomSheet(
    BuildContext context,
    double height,
    Widget child,
  ) async {
    await showModalBottomSheet(
      backgroundColor: Colors.transparent,
      context: context,
      builder: (context) {
        return Container(
          height: height,
          decoration: BoxDecoration(
            color: TheraBotColor.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(15),
              topRight: Radius.circular(15),
            ),
          ),
          child: child,
        );
      },
    );
  }

  void openDarkModeSettings(BuildContext context) {
    openBottomSheet(
      context,
      250,
      Column(
        children: <Widget>[
          const SizedBox(height: 5),
          Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: TheraBotColor.paleSky50,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 15),
            child: TitleText('Data preference'),
          ),
          const Divider(height: 0),
          _row("Mobile data & Wi-Fi"),
          const Divider(height: 0),
          _row("Wi-Fi only"),
          const Divider(height: 0),
          _row("Never"),
        ],
      ),
    );
  }

  void openDarkModeAppearanceSettings(BuildContext context) {
    openBottomSheet(
      context,
      190,
      Column(
        children: <Widget>[
          const SizedBox(height: 5),
          Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: TheraBotColor.paleSky50,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: TitleText('Dark mode appearance'),
          ),
          const Divider(height: 0),
          _row("Dim"),
          const Divider(height: 0),
          _row("Light out"),
        ],
      ),
    );
  }

  Widget _row(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 5),
      child: RadioListTile(
        value: false,
        groupValue: true,
        onChanged: (val) {},
        title: Text(text),
        controlAffinity: ListTileControlAffinity.trailing,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TheraBotColor.white,
      appBar: CustomAppBar(
        isBackButton: true,
        title: customTitleText(
          AppLocalizations.of(context).data_usage,
        ),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        children: <Widget>[
          HeaderWidget(AppLocalizations.of(context).data_saver),
          SettingRowWidget(
            AppLocalizations.of(context).data_saver,
            showCheckBox: true,
            vPadding: 15,
            showDivider: false,
            subtitle: AppLocalizations.of(context).data_saver_subtitle,
            visibleSwitch: null,
          ),
          const Divider(height: 0),
          HeaderWidget(AppLocalizations.of(context).images),
          SettingRowWidget(
            AppLocalizations.of(context).high_quality_images,
            subtitle: AppLocalizations.of(context).high_quality_images_subtitle,
            vPadding: 15,
            onPressed: () {
              openDarkModeSettings(context);
            },
            showDivider: false,
            visibleSwitch: null,
            showCheckBox: null,
          ),
          HeaderWidget(
            AppLocalizations.of(context).video,
            secondHeader: true,
          ),
          SettingRowWidget(
            AppLocalizations.of(context).high_quality_video,
            subtitle: AppLocalizations.of(context).high_quality_video_subtitle,
            vPadding: 15,
            onPressed: () {
              openDarkModeSettings(context);
            },
            visibleSwitch: null,
            showCheckBox: null,
          ),
          SettingRowWidget(
            AppLocalizations.of(context).video_autoplay,
            subtitle: AppLocalizations.of(context).video_autoplay_desc,
            vPadding: 15,
            onPressed: () {
              openDarkModeSettings(context);
            },
            showCheckBox: null,
            visibleSwitch: null,
          ),
          HeaderWidget(
            AppLocalizations.of(context).data_sync,
            secondHeader: true,
          ),
          SettingRowWidget(
            AppLocalizations.of(context).sync_data,
            showCheckBox: true,
            visibleSwitch: null,
          ),
          SettingRowWidget(
            AppLocalizations.of(context).sync_interval,
            subtitle: AppLocalizations.of(context).daily,
            showCheckBox: null,
            visibleSwitch: null,
          ),
          SettingRowWidget(
            null,
            subtitle: AppLocalizations.of(context).data_usage_desc,
            vPadding: 10,
            showCheckBox: null,
            visibleSwitch: null,
          ),
        ],
      ),
    );
  }
}
