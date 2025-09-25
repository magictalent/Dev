import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:therapistapp/helper/utility.dart';
import 'package:therapistapp/state/authState.dart';
import 'package:therapistapp/ui/page/homePage.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:therapistapp/state/languageState.dart';
import 'package:therapistapp/widgets/customFlatButton.dart';
import 'package:therapistapp/widgets/customWidgets.dart';
import 'package:therapistapp/widgets/newWidget/customLoader.dart';
import 'package:provider/provider.dart';

import 'package:therapistapp/l10n/app_localizations.dart';

class SignIn extends StatefulWidget {
  const SignIn({Key? key}) : super(key: key);
  @override
  State<StatefulWidget> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late CustomLoader loader;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  @override
  void initState() {
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    loader = CustomLoader();
    super.initState();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Widget _body(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            const SizedBox(height: 30),
            SizedBox(
              width: MediaQuery.of(context).size.width - 80,
              height: 80,
              child: Image.asset('assets/images/logo_therabot.webp'),
            ),
            const SizedBox(height: 40),
            _entryField(AppLocalizations.of(context).enter_email,
                controller: _emailController),
            _entryField(AppLocalizations.of(context).enter_password,
                controller: _passwordController, isPassword: true),
            _emailLoginButton(context),
            const SizedBox(height: 20),
            _labelButton(AppLocalizations.of(context).forget_password,
                onPressed: () {
              Navigator.of(context).pushNamed('/ForgetPasswordPage');
            }),
            _labelButton(AppLocalizations.of(context).not_have_account,
                onPressed: () {
              Navigator.of(context).pushNamed('/SignUp');
            }),
            const Divider(
              height: 30,
            ),
            const SizedBox(
              height: 30,
            ),
            const SizedBox(height: 100),
          ],
        ),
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
        controller: controller,
        keyboardType: TextInputType.emailAddress,
        style: const TextStyle(
          fontStyle: FontStyle.normal,
          fontWeight: FontWeight.normal,
        ),
        obscureText: isPassword,
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
          focusedBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(30.0)),
              borderSide: BorderSide(color: Colors.blue)),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
        ),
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

  Widget _emailLoginButton(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 35),
      child: CustomFlatButton(
        label: AppLocalizations.of(context).submit,
        onPressed: _emailLogin,
        borderRadius: 30,
      ),
    );
  }

  void _emailLogin() async {
    var state = Provider.of<AuthState>(context, listen: false);
    if (state.isbusy) {
      return;
    }
    loader.showLoader(context);
    var isValid = Utility.validateCredentials(
        context, _emailController.text, _passwordController.text);
    if (isValid) {
      String? token = await state.signIn(
          _emailController.text, _passwordController.text,
          context: context);

      loader.hideLoader();

      if (token != null) {
        SharedPreferences sharedPreferences =
            await SharedPreferences.getInstance();
        sharedPreferences.setString('token', token);
        Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => HomePage(showTermsDialog: true)));
      }
    } else {
      cprint(AppLocalizations.of(context).unable_to_login,
          errorIn: '_emailLoginButton');
      loader.hideLoader();
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageState = Provider.of<LanguageState>(context);

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: customText(AppLocalizations.of(context).signin,
            context: context, style: const TextStyle(fontSize: 20)),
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
      body: _body(context),
    );
  }
}
