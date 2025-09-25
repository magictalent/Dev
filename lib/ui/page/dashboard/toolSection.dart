import 'package:flutter/material.dart';
import 'package:therapistapp/l10n/app_localizations.dart';

class ToolSection extends StatelessWidget {
  final GlobalKey toolSectionkey;

  ToolSection({required this.toolSectionkey});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: toolSectionkey,
      padding: EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Text(
            AppLocalizations.of(context).personalized_tools_title,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10),
          Image.asset(
            'assets/images/section-img.webp',
            fit: BoxFit.cover,
          ),
          SizedBox(height: 10),
          Text(
            AppLocalizations.of(context).personalized_tools_desc,
            style: TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          ...[
            {
              'icon': Icons.edit_note,
              'title': AppLocalizations.of(context).ptools_calm,
              'desc': AppLocalizations.of(context).ptools_journal_desc,
            },
            {
              'icon': Icons.medical_services,
              'title': AppLocalizations.of(context).ptools_calm,
              'desc': AppLocalizations.of(context).ptools_calm_desc,
            },
            {
              'icon': Icons.spa,
              'title': AppLocalizations.of(context).ptools_mediation,
              'desc': AppLocalizations.of(context).ptools_mediation_desc,
            },
            {
              'icon': Icons.insights,
              'title': AppLocalizations.of(context).ptools_exercise,
              'desc': AppLocalizations.of(context).ptools_exercise_desc,
            },
          ]
              .map((e) => Container(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          e['icon'] as IconData,
                          size: 60,
                          color: Colors.blue,
                        ),
                        SizedBox(height: 18),
                        Text(
                          e['title'].toString(),
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 8),
                        Text(
                          e['desc'].toString(),
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                          textAlign: TextAlign.center,
                        )
                      ],
                    ),
                  ))
              .toList(),
          SizedBox(height: 20)
        ],
      ),
    );
  }
}
