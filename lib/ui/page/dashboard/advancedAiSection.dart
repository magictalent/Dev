import 'package:flutter/material.dart';
import 'package:therapistapp/l10n/app_localizations.dart';

class AdvancedAiSection extends StatelessWidget {
  final GlobalKey proAiServiceKey;

  AdvancedAiSection({required this.proAiServiceKey});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: proAiServiceKey,
      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        children: [
          Text(
            AppLocalizations.of(context).advanced_ai_title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10),
          Image.asset(
            'assets/images/section-img.webp',
            fit: BoxFit.cover,
          ),
          SizedBox(height: 10),
          Text(
            AppLocalizations.of(context).advanced_ai_desc,
            style: TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10),
          ...[
            {
              'icon': Icons.mic,
              'title': AppLocalizations.of(context).ai_voice,
              'desc': AppLocalizations.of(context).ai_voice_desc,
            },
            {
              'icon': Icons.remove_red_eye,
              'title': AppLocalizations.of(context).ai_mood,
              'desc': AppLocalizations.of(context).ai_mood_desc,
            },
            {
              'icon': Icons.lightbulb,
              'title': AppLocalizations.of(context).ai_sentiment,
              'desc': AppLocalizations.of(context).ai_sentiment_desc,
            },
            {
              'icon': Icons.psychology,
              'title': AppLocalizations.of(context).ai_contextual,
              'desc': AppLocalizations.of(context).ai_contextual_desc,
            },
            {
              'icon': Icons.watch,
              'title': AppLocalizations.of(context).ai_wellness,
              'desc': AppLocalizations.of(context).ai_wellness_desc,
            },
            {
              'icon': Icons.groups,
              'title': AppLocalizations.of(context).ai_group,
              'desc': AppLocalizations.of(context).ai_group_desc,
            },
          ]
              .map((e) => Container(
                    margin: EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          e['icon'] as IconData,
                          size: 40,
                          color: Colors.blue,
                        ),
                        SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e['title'].toString(),
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 10),
                              Text(
                                e['desc'].toString(),
                                style:
                                    TextStyle(fontSize: 13, color: Colors.grey),
                              )
                            ],
                          ),
                        )
                      ],
                    ),
                  ))
              .toList(),
          SizedBox(height: 20),
        ],
      ),
    );
  }
}
