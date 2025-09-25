import 'package:flutter/material.dart';
import 'package:therapistapp/l10n/app_localizations.dart';
import 'package:therapistapp/helper/utility.dart';
import 'package:therapistapp/helper/constant.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ContactUsSection extends StatefulWidget {
  final GlobalKey contactUsKey;

  ContactUsSection({required this.contactUsKey});

  @override
  State<ContactUsSection> createState() => _ContactUsSectionState();
}

class _ContactUsSectionState extends State<ContactUsSection> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isLoading = false;

  Future<void> _sendMessage(BuildContext context) async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final message = _messageController.text.trim();

    if (name.isEmpty || email.isEmpty || message.isEmpty) {
      Utility.customSnackBar(
          context, AppLocalizations.of(context).please_fill_form_carefully);
      return;
    }
    if (!Utility.validateEmail(email)) {
      Utility.customSnackBar(context,
          AppLocalizations.of(context).please_enter_valid_email_address);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final url = Uri.parse('${Constants.serverUrl}/contact/user-message');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'email': email,
          'message': message,
        }),
      );
      setState(() => _isLoading = false);

      if (response.statusCode == 200) {
        Utility.customSnackBar(
            context, AppLocalizations.of(context).thanks_for_contacting_us,
            success: true);
        _nameController.clear();
        _emailController.clear();
        _messageController.clear();
      } else {
        Utility.customSnackBar(
            context, AppLocalizations.of(context).failed_to_send_message);
      }
    } catch (e) {
      setState(() => _isLoading = false);
      Utility.customSnackBar(
          context, AppLocalizations.of(context).failed_to_send_message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      key: widget.contactUsKey,
      padding: EdgeInsets.symmetric(vertical: 24, horizontal: 24),
      child: Column(
        children: [
          // ...existing header and images...
          Container(
            margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            padding: EdgeInsets.all(12),
            child: Column(
              children: [
                Center(
                  child: Text(
                    AppLocalizations.of(context).contact_us,
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 10),
                Center(
                  child: Image.asset(
                    'assets/images/section-img.webp',
                    fit: BoxFit.cover,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16.0),
          Center(
            child: Container(
              padding: EdgeInsets.all(12),
              height: 300,
              child: Image.asset(
                'assets/images/contact.webp',
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
            padding: EdgeInsets.all(6),
            child: TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).name,
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
            padding: EdgeInsets.all(6),
            child: TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).email,
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
            padding: EdgeInsets.all(6),
            child: TextField(
              controller: _messageController,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context).message,
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Container(
            margin: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
            padding: EdgeInsets.all(6),
            child: Center(
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        side: BorderSide(color: Colors.white, width: 2.0),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        backgroundColor: Colors.blue,
                        minimumSize: Size(double.infinity, 50),
                      ),
                      onPressed:
                          _isLoading ? null : () => _sendMessage(context),
                      child: _isLoading
                          ? SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              AppLocalizations.of(context).send_message,
                              style:
                                  TextStyle(color: Colors.white, fontSize: 20),
                            ),
                    ),
                  ),
                  SizedBox(height: 90),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
