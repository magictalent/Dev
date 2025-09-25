import 'package:flutter/material.dart';
import 'package:therapistapp/model/user.dart';
import 'package:therapistapp/state/authState.dart';
import 'package:therapistapp/ui/page/settings/widgets/headerWidget.dart';
import 'package:therapistapp/ui/page/settings/widgets/settingsAppbar.dart';
import 'package:therapistapp/ui/page/settings/widgets/settingsRowWidget.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:provider/provider.dart';
import 'package:therapistapp/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AccountSettingsPage extends StatelessWidget {
  const AccountSettingsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    var user = Provider.of<AuthState>(context).userModel ?? UserModel();
    user.userName = user.userName ?? '';

    return Scaffold(
      backgroundColor: TheraBotColor.white,
      appBar: SettingsAppBar(
        title: AppLocalizations.of(context).account,
        subtitle: user.userName ?? '',
      ),
      body: ListView(
        children: <Widget>[
          HeaderWidget(AppLocalizations.of(context).login_and_security),
          SettingRowWidget(
            AppLocalizations.of(context).user_name,
            subtitle: user.userName,
            onPressed: () => _showEditDialog(
              context,
              AppLocalizations.of(context).user_name,
              user.userName ?? '',
              (newUsername, password, token) {
                Provider.of<AuthState>(context, listen: false).updateUserName(
                  context: context,
                  token: token,
                  password: password,
                  newUsername: newUsername,
                );
              },
              Icons.person,
            ),
          ),
          const Divider(height: 0),
          SettingRowWidget(
            AppLocalizations.of(context).phone,
            subtitle: user.contact,
            onPressed: () => _showEditDialog(
              context,
              AppLocalizations.of(context).phone,
              user.contact ?? '',
              (newPhone, password, token) {
                Provider.of<AuthState>(context, listen: false).updatePhone(
                  context: context,
                  token: token,
                  password: password,
                  newPhone: newPhone,
                );
              },
              Icons.phone,
            ),
          ),
          SettingRowWidget(
            AppLocalizations.of(context).email_address,
            subtitle: user.email,
            onPressed: () => _showEditEmailDialog(context, user.email ?? ''),
          ),
          // SettingRowWidget(
          //   AppLocalizations.of(context).verify_email,
          //   subtitle: user.email,
          //   navigateTo: 'VerifyEmailPage',
          // ),
          SettingRowWidget(
            AppLocalizations.of(context).password,
            onPressed: () => _showPasswordDialog(context),
          ),
          SettingRowWidget(
            AppLocalizations.of(context).country,
            onPressed: () => _showEditDialog(
              context,
              AppLocalizations.of(context).country,
              user.location ?? "",
              (token, password, newLocation) {
                Provider.of<AuthState>(context, listen: false)
                    .updateUserLocation(
                  context: context,
                  token: token,
                  password: password,
                  newLocation: newLocation,
                );
              },
              Icons.location_on,
            ),
          ),
        ],
      ),
    );
  }

  /// Stylish Edit Dialog
  void _showEditDialog(BuildContext context, String title, String currentValue,
      Function(String, String, String) onSave, IconData icon) async {
    TextEditingController updateFieldController =
        TextEditingController(text: currentValue);
    TextEditingController passwordController = TextEditingController();

    final SharedPreferences sp = await SharedPreferences.getInstance();
    final String? token = sp.getString('token');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: Row(
            children: [
              Icon(icon, color: Colors.blue),
              SizedBox(width: 8.0),
              Text(
                AppLocalizations.of(context).edit + " " + title,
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
              TextField(
                controller: updateFieldController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).enter_new + title,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText:
                      AppLocalizations.of(context).enter_current_password,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0)),
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                AppLocalizations.of(context).cancel,
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                onSave(updateFieldController.text, passwordController.text,
                    token!);
                Navigator.pop(context);
              },
              child: Text(
                AppLocalizations.of(context).save,
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showEditEmailDialog(BuildContext context, String currentEmail) async {
    TextEditingController emailController =
        TextEditingController(text: currentEmail);
    TextEditingController passwordController = TextEditingController();

    final SharedPreferences sp = await SharedPreferences.getInstance();
    final String? token = sp.getString('token');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: Row(
            children: [
              Icon(Icons.email, color: Colors.blue),
              SizedBox(width: 8.0),
              Text(
                AppLocalizations.of(context).edit_email,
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
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).enter_new_email,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: 10),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText:
                      AppLocalizations.of(context).enter_current_password,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0)),
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Cancel",
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Provider.of<AuthState>(context, listen: false).updateUserEmail(
                    context: context,
                    token: token!,
                    password: passwordController.text,
                    newEmail: emailController.text);
                Navigator.pop(context);
              },
              child: Text(
                AppLocalizations.of(context).save,
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            // TextButton(
            //   onPressed: () {
            //     Navigator.pop(context);
            //     Navigator.pushNamed(context, 'VerifyEmailPage');
            //   },
            //   child: Text(
            //     "Verify Email",
            //     style: TextStyle(
            //       color: Colors.green,
            //       fontWeight: FontWeight.bold,
            //     ),
            //   ),
            // ),
          ],
        );
      },
    );
  }

  /// Stylish Password Change Dialog
  void _showPasswordDialog(BuildContext context) async {
    TextEditingController newPasswordController = TextEditingController();
    TextEditingController passwordController = TextEditingController();

    final SharedPreferences sp = await SharedPreferences.getInstance();
    final String? token = sp.getString('token');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: Row(
            children: [
              Icon(Icons.lock, color: Colors.blue),
              SizedBox(width: 8.0),
              Text(
                AppLocalizations.of(context).change_password,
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
              TextField(
                controller: newPasswordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).enter_new_password,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
              ),
              SizedBox(height: 15),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText:
                      AppLocalizations.of(context).enter_current_password,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.0)),
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                AppLocalizations.of(context).cancel,
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Provider.of<AuthState>(context, listen: false)
                    .updateUserPassword(
                        context: context,
                        token: token!,
                        password: passwordController.text,
                        newPassword: newPasswordController.text);
                Navigator.pop(context);
              },
              child: Text(
                AppLocalizations.of(context).save,
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
