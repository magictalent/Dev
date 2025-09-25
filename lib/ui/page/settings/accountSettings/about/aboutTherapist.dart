import 'package:flutter/material.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:therapistapp/widgets/customAppBar.dart';
import 'package:therapistapp/widgets/customWidgets.dart';
import 'package:therapistapp/l10n/app_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:therapistapp/helper/constant.dart';
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'package:therapistapp/state/languageState.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({Key? key}) : super(key: key);

  Future<Map<String, dynamic>> fetchAboutInfo(BuildContext context) async {
    final url = Uri.parse('${Constants.serverUrl}/settings/about');
    final response = await http.get(url, headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Accept': 'application/json; charset=utf-8',
    });
    if (response.statusCode == 200) {
      // Ensure proper UTF-8 decoding
      final String responseBody = utf8.decode(response.bodyBytes);
      return jsonDecode(responseBody) as Map<String, dynamic>;
    } else {
      throw Exception(AppLocalizations.of(context).failed_to_load_about_info);
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageState = Provider.of<LanguageState>(context);
    final langKey = languageState.isEnglish ? 'en' : 'es';

    return Scaffold(
      backgroundColor: TheraBotColor.white,
      appBar: CustomAppBar(
        isBackButton: true,
        title:
            customTitleText(AppLocalizations.of(context).about_therapist_app),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: fetchAboutInfo(context),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
                child: Text(
              AppLocalizations.of(context).failed_to_load_about_info,
              style: const TextStyle(color: Colors.red),
            ));
          } else if (!snapshot.hasData) {
            return Center(
                child: Text(
              AppLocalizations.of(context).no_about_info_available,
              style: const TextStyle(color: Colors.grey),
            ));
          }

          final data = snapshot.data!;
          final appName = (data['app_name'] is Map)
              ? data['app_name'][langKey] ?? ''
              : (data['app_name'] ?? '');
          final description = (data['description'] is Map)
              ? data['description'][langKey] ?? ''
              : (data['description'] ?? '');
          final features = (data['features'] is Map)
              ? List<String>.from(data['features'][langKey] ?? [])
              : (data['features'] is List)
                  ? List<String>.from(data['features'])
                  : <String>[];
          final version = data['version'] ?? '';
          final contactEmail = data['contact_email'] ?? '';

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // App Name
                Center(
                  child: Text(
                    appName,
                    style: const TextStyle(
                        fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 18),
                // Version
                if (version.isNotEmpty)
                  Center(
                    child: Text(
                      "${AppLocalizations.of(context).version}: $version",
                      style: const TextStyle(color: Colors.grey, fontSize: 14),
                    ),
                  ),
                const SizedBox(height: 28),
                // Description
                Text(
                  description,
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.justify,
                ),
                const SizedBox(height: 28),
                // Features
                if (features.isNotEmpty) ...[
                  Text(
                    AppLocalizations.of(context).key_features,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 10),
                  ...features.map((feature) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("• ",
                                style: TextStyle(
                                    fontSize: 16, color: Colors.blue)),
                            Expanded(
                              child: Text(
                                feature,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: 28),
                ],
                // Contact Email
                if (contactEmail.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context).contact_email,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () async {
                          final uri = Uri(
                            scheme: 'mailto',
                            path: contactEmail,
                          );
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri);
                          }
                        },
                        child: Text(
                          contactEmail,
                          style: const TextStyle(
                            color: Colors.blue,
                            fontSize: 16,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
