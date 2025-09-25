import 'package:flutter/material.dart';
import 'package:therapistapp/l10n/app_localizations.dart';


class TermsDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.0),
      ),
      title: Row(
        children: [
          Icon(Icons.info, color: Colors.blue),
          SizedBox(width: 8.0),
          Text(
            AppLocalizations.of(context).terms_title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18.0,
              color: Colors.black87,
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Divider(color: Colors.grey.shade300),
            SizedBox(height: 10.0),
            _buildInfoItem(
              context,
              AppLocalizations.of(context).terms_context1,
            ),
            SizedBox(height: 20.0),
            _buildInfoItem(
              context,
              AppLocalizations.of(context).terms_context2,
            ),
            SizedBox(height: 20.0),
            _buildInfoItem(
              context,
              AppLocalizations.of(context).terms_context3,
            ),
            SizedBox(height: 10.0),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(
            AppLocalizations.of(context).terms_button,  
            style: TextStyle(
              color: Colors.blue,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem(BuildContext context, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.check_circle_outline, color: Colors.blue, size: 20.0),
        SizedBox(width: 10.0),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14.0,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
