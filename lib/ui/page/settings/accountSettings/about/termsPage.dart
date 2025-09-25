import 'package:flutter/material.dart';
import 'package:therapistapp/l10n/app_localizations.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
      title: Text(AppLocalizations.of(context).terms_title),
      ),
      body: Padding(
      padding: const EdgeInsets.all(16.0),
      child: SingleChildScrollView(
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoItem(
          context,
          '• ${AppLocalizations.of(context).terms_context1}',
          ),
          SizedBox(height: 20.0),
          _buildInfoItem(
          context,
          '• ${AppLocalizations.of(context).terms_context2}',
          ),
          SizedBox(height: 20.0),
          _buildInfoItem(
          context,
          '• ${AppLocalizations.of(context).terms_context3}',
          ),
          SizedBox(height: 30.0),
        ],
        ),
      ),
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 10.0),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16.0,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
