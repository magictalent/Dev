import 'package:flutter/material.dart';
import 'package:therapistapp/helper/utility.dart';
import 'package:therapistapp/state/authState.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:therapistapp/widgets/customFlatButton.dart';
import 'package:therapistapp/state/languageState.dart';
import 'package:therapistapp/widgets/customWidgets.dart';
import 'package:provider/provider.dart';
import 'package:therapistapp/l10n/app_localizations.dart';

class ForgetPasswordPage extends StatefulWidget {
  const ForgetPasswordPage({Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() => _ForgetPasswordPageState();
}

class _ForgetPasswordPageState extends State<ForgetPasswordPage> {
  late FocusNode _focusNode;
  late TextEditingController _emailController;
  late TextEditingController _codeController;
  late TextEditingController _newPasswordController;
  bool _showResetFields = false;
  bool _isLoading = false;

  @override
  void initState() {
    _focusNode = FocusNode();
    _emailController = TextEditingController();
    _codeController = TextEditingController();
    _newPasswordController = TextEditingController();
    _focusNode.requestFocus();
    super.initState();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _emailController.dispose();
    _codeController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Widget _body(BuildContext context) {
    return Container(
      height: context.height,
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            width: MediaQuery.of(context).size.width - 80,
            height: 80,
            child: Image.asset('assets/images/logo_therabot.webp'),
          ),
          _label(),
          const SizedBox(height: 50),
          _entryField(AppLocalizations.of(context).enter_email,
              controller: _emailController),
          if (_showResetFields) ...[
            _entryField(AppLocalizations.of(context).enter_reset_code,
                controller: _codeController),
            _entryField(AppLocalizations.of(context).enter_new_password,
                controller: _newPasswordController, isPassword: true),
          ],
          _submitButton(context),
        ],
      ),
    );
  }

  Widget _entryField(String hint,
      {required TextEditingController controller, bool isPassword = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 15),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(30),
      ),
      child: TextField(
        focusNode: controller == _emailController ? _focusNode : null,
        controller: controller,
        keyboardType: TextInputType.emailAddress,
        style: const TextStyle(
            fontStyle: FontStyle.normal, fontWeight: FontWeight.normal),
        obscureText: isPassword,
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(30.0)),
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
      margin: const EdgeInsets.symmetric(vertical: 15),
      width: MediaQuery.of(context).size.width,
      child: CustomFlatButton(
        label: _showResetFields
            ? AppLocalizations.of(context).reset_password
            : AppLocalizations.of(context).submit,
        onPressed: _isLoading ? null : _submit,
        borderRadius: 30,
      ),
    );
  }

  Widget _label() {
    return Container(
      child: Column(
        children: <Widget>[
          customText(
            _showResetFields
                ? AppLocalizations.of(context)
                    .enter_code_sent_to_email_and_your_new_password
                : AppLocalizations.of(context).forget_password_title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: customText(
              _showResetFields
                  ? AppLocalizations.of(context)
                      .check_your_email_for_the_reset_code
                  : AppLocalizations.of(context).forget_password_desc,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.black54),
              textAlign: TextAlign.center,
            ),
          )
        ],
      ),
    );
  }

  void _submit() async {
    if (!_showResetFields) {
      // Step 1: Request reset code
      final email = _emailController.text.trim();
      if (email.isEmpty) {
        Utility.customSnackBar(
            context, AppLocalizations.of(context).email_field_cannot_be_empty);
        return;
      }
      var isValidEmail = Utility.validateEmail(email);
      if (!isValidEmail) {
        Utility.customSnackBar(context,
            AppLocalizations.of(context).please_enter_valid_email_address);
        return;
      }
      setState(() => _isLoading = true);
      var state = Provider.of<AuthState>(context, listen: false);
      bool success = await state.forgetPassword(email, context: context);
      setState(() => _isLoading = false);
      if (success) {
        setState(() {
          _showResetFields = true;
        });
      }
      // If not success, do not move to next step
    } else {
      // Step 2: Submit code and new password
      if (_codeController.text.isEmpty || _newPasswordController.text.isEmpty) {
        Utility.customSnackBar(context,
            AppLocalizations.of(context).code_and_new_password_cannot_be_empty);
        return;
      }
      setState(() => _isLoading = true);
      var state = Provider.of<AuthState>(context, listen: false);
      bool success = await state.resetPassword(
        email: _emailController.text.trim(),
        code: _codeController.text.trim(),
        newPassword: _newPasswordController.text,
        context: context,
      );
      setState(() => _isLoading = false);
      if (success) {
        Navigator.of(context).pushReplacementNamed('/SignIn');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageState = Provider.of<LanguageState>(context);
    return Scaffold(
      appBar: AppBar(
        title: customText(
          AppLocalizations.of(context).forget_password_title,
          context: context,
          style: const TextStyle(fontSize: 20),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => languageState.toggleLanguage(),
            icon: Image.asset(
              languageState.isEnglish
                  ? 'assets/images/en.webp'
                  : 'assets/images/es.webp',
              width: 24,
            ),
          ),
        ],
      ),
      body: _body(context),
    );
  }
}
