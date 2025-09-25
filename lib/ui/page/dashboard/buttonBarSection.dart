import 'package:flutter/material.dart';
import 'package:therapistapp/l10n/app_localizations.dart';

class ButtonBarSection extends StatelessWidget {
  final GlobalKey readMoreKey;
  final GlobalKey funFactsKey;
  final GlobalKey subscriptionKey;
  final GlobalKey contactUsKey;

  ButtonBarSection({
    required this.readMoreKey,
    required this.funFactsKey,
    required this.subscriptionKey,
    required this.contactUsKey,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _navigationButton(Icons.build, AppLocalizations.of(context).read_more, readMoreKey),
              SizedBox(width: 16),
              _navigationButton(Icons.info, AppLocalizations.of(context).fun_facts, funFactsKey),
            ],
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _navigationButton(Icons.subscriptions, AppLocalizations.of(context).subscription, subscriptionKey),
              SizedBox(width: 16),
              _navigationButton(Icons.contact_mail, AppLocalizations.of(context).contact_us, contactUsKey),
            ],
          ),
        ],
      ),
    );
  }

  Widget _navigationButton(IconData icon, String target, GlobalKey key) {
    return Expanded(
      child: ElevatedButton(
        onPressed: () {
          // Scroll to the target section
          Scrollable.ensureVisible(
            key.currentContext!,
            duration: Duration(seconds: 1),
            alignment: 0.5,
            curve: Curves.easeInOut,
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            SizedBox(width: 8),
            Text(target),
          ],
        ),
      ),
    );
  }
}