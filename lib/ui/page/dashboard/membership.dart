import 'package:flutter/material.dart';
import 'package:therapistapp/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:therapistapp/state/subscriptionState.dart';

class Membership extends StatelessWidget {
  final GlobalKey subscriptionKey;

  Membership({required this.subscriptionKey});

  @override
  Widget build(BuildContext context) {
    return Consumer<SubscriptionState>(
      builder: (context, subscriptionState, child) {
        List<Map<String, dynamic>> plans = [
          {
            'icon': Icons.star_border,
            'planNameShow': AppLocalizations.of(context).subs_basic,
            'planName': 'basic',
            'price': 0.0,
            'benefits': [
              {
                'text': AppLocalizations.of(context).subscriptionResponse,
                'limit': 3
              },
            ]
          },
          {
            'icon': Icons.upgrade,
            'planNameShow': AppLocalizations.of(context).subs_enhanced,
            'planName': 'pro',
            'price': 29.0,
            'benefits': [
              {
                'text': AppLocalizations.of(context).subscriptionResponse,
                'limit': 50
              },
            ]
          },
          {
            'icon': Icons.all_inclusive,
            'planNameShow': AppLocalizations.of(context).subs_premium,
            'planName': 'premium',
            'price': 49.0,
            'benefits': [
              {
                'text': AppLocalizations.of(context).subscriptionResponse,
                'limit': 1000
              },
            ]
          }
        ];

        return Container(
          key: subscriptionKey,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            children: [
              Text(
                AppLocalizations.of(context).subscription,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Image.asset(
                'assets/images/section-img.webp',
                fit: BoxFit.cover,
              ),
              ...plans
                  .map((e) => _membershipCard(context, e, subscriptionState))
                  .toList(),
            ],
          ),
        );
      },
    );
  }

  Widget _membershipCard(BuildContext context, Map<String, dynamic> data,
      SubscriptionState subscriptionState) {
    final currentSubscription =
        subscriptionState.subscriptionModel?.planName ?? "basic";
    return Container(
      margin: EdgeInsets.symmetric(vertical: 12, horizontal: 36),
      padding: EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            data['icon'],
            size: 60,
            color: Colors.blue,
          ),
          SizedBox(width: 16),
          Text(
            data['planNameShow'],
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            '\$ ${data['price']}',
            style: TextStyle(fontSize: 30, color: Colors.blue),
          ),
          SizedBox(height: 16),
          ...data['benefits'].map<Widget>((benefit) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  benefit['text'],
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black,
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  (benefit['limit'] ?? 'N/A').toString(),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.blue,
                  ),
                ),
              ],
            );
          }).toList(),
          SizedBox(height: 16),
          if (currentSubscription == data['planName'])
            Container(
              padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                AppLocalizations.of(context).current_plan,
                style:
                    TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            )
          else
            ElevatedButton(
              onPressed: () async {
                final subscriptionState =
                    Provider.of<SubscriptionState>(context, listen: false);
                await subscriptionState.payWithStripeSheet(
                  context,
                  data['price'],
                  data['planName'],
                  () {},
                  (errorMsg) {
                    showPaymentErrorDialog(context, errorMsg);
                  },
                );
              },
              child: Text(
                AppLocalizations.of(context).get_started,
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Reusable success dialog
  void showPaymentSuccessDialog(BuildContext context, String planNameShow) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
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
              AppLocalizations.of(context).payment_successful_desc_former +
                  planNameShow +
                  AppLocalizations.of(context).payment_successful_desc_later,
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
              Navigator.pop(context);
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
      ),
    );
  }

// Reusable error dialog
  void showPaymentErrorDialog(BuildContext context, String errorMsg) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        title: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(width: 8.0),
            Text(
              AppLocalizations.of(context).error,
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
              errorMsg,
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
              Navigator.pop(context);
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
      ),
    );
  }
}
