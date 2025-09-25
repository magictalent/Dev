import 'package:flutter/material.dart';
import 'package:therapistapp/helper/utility.dart';
import 'package:therapistapp/state/authState.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:therapistapp/widgets/customFlatButton.dart';
import 'package:therapistapp/widgets/customWidgets.dart';
import 'package:therapistapp/widgets/newWidget/customLoader.dart';
import 'package:provider/provider.dart';
import 'package:therapistapp/state/languageState.dart';

import 'package:therapistapp/l10n/app_localizations.dart';

class Signup extends StatefulWidget {
  final VoidCallback? loginCallback;

  const Signup({Key? key, this.loginCallback}) : super(key: key);
  @override
  State<StatefulWidget> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmController;
  late CustomLoader loader;
  final _formKey = GlobalKey<FormState>();
  @override
  void initState() {
    loader = CustomLoader();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Widget _body(BuildContext context) {
    return Container(
      height: context.height - 88,
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            SizedBox(
              width: MediaQuery.of(context).size.width - 80,
              height: 80,
              child: Image.asset('assets/images/logo_therabot.webp'),
            ),
            _entryField(AppLocalizations.of(context).name,
                controller: _nameController),
            _entryField(AppLocalizations.of(context).enter_email,
                controller: _emailController, isEmail: true),
            _entryField(AppLocalizations.of(context).enter_password,
                controller: _passwordController, isPassword: true),
            _entryField(AppLocalizations.of(context).confirm_password,
                controller: _confirmController, isPassword: true),
            _submitButton(context),
            const SizedBox(height: 30),
            _labelButton(AppLocalizations.of(context).have_account,
                onPressed: () {
              Navigator.of(context).pushNamed('/SignIn');
            }),
            const Divider(height: 30),
            const SizedBox(height: 30),
          ],
        ),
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
      margin: const EdgeInsets.symmetric(vertical: 35),
      child: CustomFlatButton(
        label: AppLocalizations.of(context).signup,
        onPressed: () => _submitForm(context),
        borderRadius: 30,
      ),
    );
  }

  Widget _labelButton(String title, {Function? onPressed}) {
    return TextButton(
      onPressed: () {
        if (onPressed != null) {
          onPressed();
        }
      },
      child: Text(
        title,
        style: TextStyle(
            color: TheraBotColor.dodgeBlue, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _submitForm(BuildContext context) async {
    if (_nameController.text.isEmpty) {
      Utility.customSnackBar(
          context, AppLocalizations.of(context).please_enter_name);
      return;
    }
    if (_nameController.text.length > 27) {
      Utility.customSnackBar(
          context, AppLocalizations.of(context).name_length_cannot_exceed);
      return;
    }
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      Utility.customSnackBar(
          context, AppLocalizations.of(context).please_fill_form_carefully);
      return;
    } else if (_passwordController.text.length < 8) {
      Utility.customSnackBar(context,
          AppLocalizations.of(context).password_must_be_at_least_8_chars);
      return;
    } else if (_passwordController.text != _confirmController.text) {
      Utility.customSnackBar(
          context, AppLocalizations.of(context).password_and_confrim_missmatch);
      return;
    }

    loader.showLoader(context);
    final state = Provider.of<AuthState>(context, listen: false);
    final success = await state.signUp(
      username: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      context: context,
    );
    loader.hideLoader();

    if (success == true) {
      Navigator.of(context).pushNamed(
        '/VerifyEmailPage',
        arguments: _emailController.text,
      );
    } else {
      Utility.customSnackBar(
          context, AppLocalizations.of(context).email_verification_failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageState = Provider.of<LanguageState>(context);
    return Scaffold(
      appBar: AppBar(
        title: customText(
          AppLocalizations.of(context).signup,
          context: context,
          style: const TextStyle(fontSize: 20),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => languageState.toggleLanguage(), // **Pass context**
            icon: Image.asset(
              languageState.isEnglish // **Call english() with context**
                  ? 'assets/images/en.webp'
                  : 'assets/images/es.webp',
              width: 24,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(child: _body(context)),
    );
  }
}
