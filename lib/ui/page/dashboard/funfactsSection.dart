// import 'package:flutter/material.dart';
// import 'package:therapistapp/l10n/app_localizations.dart';

// class Funfactssection extends StatelessWidget {
//   final GlobalKey funFactsKey;

//   Funfactssection({required this.funFactsKey});

//   @override
//   Widget build(BuildContext context) {
//     List<Map<String, dynamic>> funfacts = [
//       {
//         'icon': Icons.people,
//         'number': 5000,
//         'text': AppLocalizations.of(context).fun_total_users,
//       },
//       {
//         'icon': Icons.message,
//         'number': 12000,
//         'text': AppLocalizations.of(context).fun_therapy_sessions,
//       },
//       {
//         'icon': Icons.emoji_emotions_outlined,
//         'number': 4500,
//         'text': AppLocalizations.of(context).fun_happy,
//       },
//       {
//         'icon': Icons.calendar_month,
//         'number': 10,
//         'text': AppLocalizations.of(context).fun_experience,
//       },
//       {
//         'icon': Icons.access_time,
//         'number': 24,
//         'text': AppLocalizations.of(context).fun_available,
//       },
//       {
//         'icon': Icons.thumb_up,
//         'number': 90,
//         'text': AppLocalizations.of(context).fun_satisfaction,
//       },
//     ];

//     return Container(
//       key: funFactsKey,
//       padding: EdgeInsets.symmetric(horizontal: 16),
//       child: Column(
//         children: [
//           SizedBox(height: 20),
//           Text(
//             AppLocalizations.of(context).did_you_know,
//             style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//             textAlign: TextAlign.center,
//           ),
//           SizedBox(height: 10),
//           Image.asset(
//             'assets/images/section-img.webp',
//             fit: BoxFit.cover,
//           ),
//           SizedBox(height: 20),
//           ...funfacts
//             .map((e) => Container(
//                   width: double.infinity,
//                   // padding: EdgeInsets.symmetric(vertical: 24),
//                   color: Colors.blue,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     children: [
//                       Icon(
//                         e['icon'] as IconData,
//                         size: 70,
//                         color: Colors.white,
//                       ),
//                       SizedBox(height: 18),
//                       Text(
//                         e['number'].toString(),
//                         style: TextStyle(
//                             fontSize: 28,
//                             color: Colors.white,
//                             fontWeight: FontWeight.bold),
//                       ),
//                       SizedBox(height: 8),
//                       Text(
//                         e['text'].toString(),
//                         style: TextStyle(fontSize: 13, color: Colors.white),
//                         textAlign: TextAlign.center,
//                       ),
//                       SizedBox(height: 10),
//                       Divider(
//                         color: Colors.white,
//                         thickness: 1,
//                         indent: 50,
//                         endIndent: 50,
//                       ),
//                     ],
//                   ),
//                 ))
//             .toList(),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:therapistapp/helper/constant.dart';
import 'package:therapistapp/l10n/app_localizations.dart';

class Funfactssection extends StatelessWidget {
  final GlobalKey funFactsKey;

  Funfactssection({required this.funFactsKey});

  Future<List<Map<String, dynamic>>> fetchFunFacts(BuildContext context) async {
    final url = Uri.parse('${Constants.serverUrl}/funfacts/get-all');
    final response = await http.get(url, headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Accept': 'application/json; charset=utf-8',
    });
    if (response.statusCode == 200) {
      // Ensure proper UTF-8 decoding
      final String responseBody = utf8.decode(response.bodyBytes);
      final data = jsonDecode(responseBody);
      final funfacts = List<Map<String, dynamic>>.from(data['funfacts']);
      // Remove any funfact with icon == "free_break" and text == "Free Trial Ended"
      funfacts.removeWhere((fact) =>
          fact['icon'] == 'free_break' && fact['text'] == 'Free Trial Ended');
      return funfacts;
    } else {
      throw Exception(AppLocalizations.of(context).failed_to_load_funfacts);
    }
  }

  IconData _iconFromString(String iconName) {
    switch (iconName) {
      case 'people':
        return Icons.people;
      case 'subscriptions':
        return Icons.subscriptions;
      case 'message':
        return Icons.message;
      case 'calendar_month':
        return Icons.calendar_month;
      case 'person_add':
        return Icons.person_add;
      case 'access_time':
        return Icons.access_time;
      case 'emoji_emotions_outlined':
        return Icons.emoji_emotions_outlined;
      case 'thumb_up':
        return Icons.thumb_up;
      default:
        return Icons.info;
    }
  }

  String _localizedFunFactText(BuildContext context, String key) {
    switch (key) {
      case 'Registered Users':
        return AppLocalizations.of(context).registered_users;
      case 'Active Subscriptions':
        return AppLocalizations.of(context).active_subscriptions;
      case 'Therapy Sessions':
        return AppLocalizations.of(context).therapy_sessions;
      case 'Days Online':
        return AppLocalizations.of(context).days_online;
      case 'Signups (7 days)':
        return AppLocalizations.of(context).signups_7_days;
      case 'Available Hours':
        return AppLocalizations.of(context).available_hours;
      // Add more as needed
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: fetchFunFacts(context),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(
              child: Text(
            AppLocalizations.of(context).failed_to_load_funfacts,
            style: TextStyle(color: Colors.red),
          ));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
              child: Text(
            AppLocalizations.of(context).no_funfacts_available,
            style: TextStyle(color: Colors.grey),
          ));
        }

        final funfacts = snapshot.data!;
        return Container(
          key: funFactsKey,
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              SizedBox(height: 20),
              Text(
                AppLocalizations.of(context).did_you_know,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              Image.asset(
                'assets/images/section-img.webp',
                fit: BoxFit.cover,
              ),
              SizedBox(height: 20),
              ...funfacts
                  .map((e) => Container(
                        width: double.infinity,
                        color: Colors.blue,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(
                              _iconFromString(e['icon'].toString()),
                              size: 70,
                              color: Colors.white,
                            ),
                            SizedBox(height: 18),
                            Text(
                              e['number'].toString(),
                              style: TextStyle(
                                  fontSize: 28,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 8),
                            Text(
                              _localizedFunFactText(
                                  context, e['text'].toString()),
                              style:
                                  TextStyle(fontSize: 13, color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 10),
                            Divider(
                              color: Colors.white,
                              thickness: 1,
                              indent: 50,
                              endIndent: 50,
                            ),
                          ],
                        ),
                      ))
                  .toList(),
            ],
          ),
        );
      },
    );
  }
}
