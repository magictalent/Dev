import 'package:flutter/material.dart';
import 'package:therapistapp/l10n/app_localizations.dart';
import 'package:therapistapp/ui/page/dashboard/dashboard.dart';

class CustomSuccessDialog extends StatelessWidget {
  final String planName;

  CustomSuccessDialog({required this.planName});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      title: Row(
        children: [
          Icon(Icons.check_circle_outline, color: Colors.green),
          SizedBox(width: 8.0),
          Text(
            AppLocalizations.of(context).payment_successful,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18.0,
              color: Colors.black87,
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(color: Colors.grey.shade300),
          SizedBox(height: 10.0),
          Text(
            "${AppLocalizations.of(context).payment_successful_desc_former} $planName ${AppLocalizations.of(context).payment_successful_desc_later}",
            style: TextStyle(
              fontSize: 14.0,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.pop(context); // Close the dialog
            }
            // Ensure user is back on the dashboard and nothing else is in stack
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => Dashboard(
                  scaffoldKey: GlobalKey<ScaffoldState>(),
                ),
              ),
              (route) => false, // Clear all previous routes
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
  }

  static void show(BuildContext context, String planName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return CustomSuccessDialog(planName: planName);
      },
    );
  }
}
