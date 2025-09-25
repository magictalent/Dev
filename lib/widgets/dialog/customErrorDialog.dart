import 'package:flutter/material.dart';
import 'package:therapistapp/l10n/app_localizations.dart';
import 'package:therapistapp/ui/page/dashboard/dashboard.dart';

class CustomErrorDialog {
  static void show(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            AppLocalizations.of(context).error,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.pop(context); // Close the dialog
                }
                // Always ensure navigation returns to Dashboard
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => Dashboard(
                      scaffoldKey: GlobalKey<ScaffoldState>(),
                    ),
                  ),
                  (route) => false,
                );
              },
              child: Text(
                AppLocalizations.of(context).ok,
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
