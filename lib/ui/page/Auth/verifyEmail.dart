import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:therapistapp/state/authState.dart';
import 'package:therapistapp/helper/enum.dart';
import 'package:therapistapp/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:therapistapp/ui/page/Auth/signin.dart';
import 'package:therapistapp/widgets/customFlatButton.dart';
import 'package:therapistapp/helper/utility.dart';

class VerifyEmailPage extends StatefulWidget {
  final String email;

  const VerifyEmailPage({Key? key, required this.email}) : super(key: key);

  @override
  _VerifyEmailPageState createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _codeController = TextEditingController();
  bool _isLoading = false;
  AuthStatus authStatus = AuthStatus.NOT_DETERMINED;

  Widget _body(BuildContext context) {
    var state = Provider.of<AuthState>(context);
    bool emailVerified = state.userModel?.isEmailVerified ?? false;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: MediaQuery.of(context).size.height,
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: emailVerified
                  ? <Widget>[
                      NotifyText(
                        title:
                            AppLocalizations.of(context).email_verified_message,
                        subTitle: AppLocalizations.of(context)
                            .email_verified_subtitle,
                      ),
                    ]
                  : <Widget>[
                      NotifyText(
                        title: AppLocalizations.of(context).verify_email_main,
                        subTitle:
                            AppLocalizations.of(context).verify_email_desc,
                      ),
                      const SizedBox(height: 30),
                      _entryField(
                        AppLocalizations.of(context).enter_verification_code,
                        controller: _codeController,
                      ),
                      _isLoading
                          ? CircularProgressIndicator()
                          : _submitButton(context),
                    ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _entryField(String hint,
      {required TextEditingController controller,
      bool isPassword = false,
      bool isEmail = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(30),
      ),
      child: TextField(
        controller: controller,
        keyboardType: isEmail ? TextInputType.emailAddress : TextInputType.text,
        style: const TextStyle(
          fontStyle: FontStyle.normal,
          fontWeight: FontWeight.normal,
        ),
        obscureText: isPassword,
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(
              Radius.circular(30.0),
            ),
            borderSide: BorderSide(color: Colors.blue),
          ),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        ),
      ),
    );
  }

  Widget _submitButton(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 25),
      child: CustomFlatButton(
        label: AppLocalizations.of(context).verify,
        onPressed: () async {
          final code = _codeController.text.trim();
          if (code.isEmpty) {
            Utility.customSnackBar(
                context, AppLocalizations.of(context).please_enter_code);
            return;
          }
          setState(() => _isLoading = true);

          var state = Provider.of<AuthState>(context, listen: false);
          final success = await state.verifyEmail(
            email: widget.email,
            code: code,
          );

          setState(() => _isLoading = false);

          if (success) {
            Utility.customSnackBar(
                context, AppLocalizations.of(context).email_verified_message,
                success: true);
            // Update AuthStatus and isEmailVerified now
            authStatus = AuthStatus.LOGGED_IN;
            state.userModel?.isEmailVerified = true;

            // Save FCM token to SharedPreferences
            final fcmToken = state.userModel?.fcmToken ?? '';
            if (fcmToken.isNotEmpty) {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('token', fcmToken);
            }

            // Navigate to HomePage
            if (mounted) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => SignIn()),
                (route) => false,
              );
            }
          } else {
            Utility.customSnackBar(context,
                AppLocalizations.of(context).invalid_verification_code);
          }
        },
        borderRadius: 30,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).verify_email),
      ),
      body: _body(context),
    );
  }
}

class NotifyText extends StatelessWidget {
  final String title;
  final String subTitle;

  const NotifyText({Key? key, required this.title, required this.subTitle})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        Text(
          subTitle,
          style: TextStyle(fontSize: 16),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
