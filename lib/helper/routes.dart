import 'package:flutter/material.dart';
import 'package:therapistapp/ui/page/Auth/verifyEmail.dart';
import 'package:therapistapp/ui/page/common/splash.dart';
import 'package:therapistapp/ui/page/settings/accountSettings/about/aboutTherapist.dart';
import 'package:therapistapp/ui/page/settings/accountSettings/accessibility/accessibility.dart';
import 'package:therapistapp/ui/page/settings/accountSettings/accountSettingsPage.dart';
import 'package:therapistapp/ui/page/settings/accountSettings/dataUsage/dataUsagePage.dart';
import 'package:therapistapp/ui/page/settings/accountSettings/notifications/notificationPage.dart';
// import 'package:therapistapp/ui/page/settings/accountSettings/privacyAndSafety/privacyAndSafetyPage.dart';
import 'package:therapistapp/ui/page/settings/accountSettings/proxy/proxyPage.dart';
import 'package:therapistapp/ui/page/commonSense.dart';
import 'package:therapistapp/ui/page/settings/settingsAndPrivacyPage.dart';

import 'customRoute.dart';
import '../ui/page/Auth/forgetPasswordPage.dart';
import '../ui/page/Auth/signin.dart';
import '../ui/page/Auth/signup.dart';
import '../ui/page/message/chatScreenPage.dart' as message;
import '../ui/page/profile/profilePage.dart';
import '../widgets/customWidgets.dart';

class Routes {
  static dynamic route() {
    return {
      'SplashPage': (BuildContext context) => const SplashPage(),
    };
  }

  static void sendNavigationEventToFirebase(String? path) {
    if (path != null && path.isNotEmpty) {}
  }

  static Route? onGenerateRoute(RouteSettings settings) {
    final List<String> pathElements = settings.name!.split('/');
    if (pathElements[0] != '' || pathElements.length == 1) {
      return null;
    }
    switch (pathElements[1]) {
      case "ProfilePage":
        return CustomRoute(builder: (BuildContext context) => ProfilePage());
      case "SignIn":
        return CustomRoute<bool>(builder: (BuildContext context) => SignIn());
      case "SignUp":
        return CustomRoute<bool>(builder: (BuildContext context) => Signup());
      case "ForgetPasswordPage":
        return CustomRoute<bool>(
            builder: (BuildContext context) => const ForgetPasswordPage());
      case "ChatScreenPage":
        return CustomRoute<bool>(
            builder: (BuildContext context) => const message.ChatScreenPage());
      case "SettingsAndPrivacyPage":
        return CustomRoute<bool>(
          builder: (BuildContext context) => const SettingsAndPrivacyPage(),
        );
      case "AccountSettingsPage":
        return CustomRoute<bool>(
          builder: (BuildContext context) => const AccountSettingsPage(),
        );
      // case "PrivacyAndSaftyPage":
      //   return CustomRoute<bool>(
      //     builder: (BuildContext context) => const PrivacyAndSaftyPage(),
      //   );
      case "NotificationPage":
        return CustomRoute<bool>(
          builder: (BuildContext context) => const NotificationPage(),
        );
      // case "DirectMessagesPage":
      //   return CustomRoute<bool>(
      //     builder: (BuildContext context) => const DirectMessagesPage(),
      //   );
      case "DataUsagePage":
        return CustomRoute<bool>(
          builder: (BuildContext context) => const DataUsagePage(),
        );
      case "AccessibilityPage":
        return CustomRoute<bool>(
          builder: (BuildContext context) => const AccessibilityPage(),
        );
      case "ProxyPage":
        return CustomRoute<bool>(
          builder: (BuildContext context) => const ProxyPage(),
        );
      case "AboutPage":
        return CustomRoute<bool>(
          builder: (BuildContext context) => const AboutPage(),
        );
      case "VerifyEmailPage":
        return CustomRoute<bool>(
          builder: (BuildContext context) => VerifyEmailPage(
            email: settings.arguments as String,
          ),
        );
      case "CommonSense":
        return CustomRoute<bool>(
          builder: (BuildContext context) => CommonSensePage(
            title: settings.arguments as String,
          ),
        );
      default:
        return onUnknownRoute(const RouteSettings(name: '/Feature'));
    }
  }

  static Route onUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(
          title: customTitleText(
            settings.name!.split('/')[1],
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Text('${settings.name!.split('/')[1]} Comming soon..'),
        ),
      ),
    );
  }
}
