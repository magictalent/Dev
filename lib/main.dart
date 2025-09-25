import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:therapistapp/state/appState.dart' as therapist_app;
import 'package:therapistapp/state/authState.dart';
import 'package:therapistapp/state/languageState.dart';
import 'package:therapistapp/state/subscriptionState.dart';
import 'package:therapistapp/ui/theme/theme.dart';
import 'package:therapistapp/helper/routes.dart';
import 'package:therapistapp/l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';

// Mobile-only packages
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter_stripe/flutter_stripe.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isAndroid || Platform.isIOS) {
    // Initialize mobile-only services
    MobileAds.instance.initialize();
    Stripe.publishableKey = "pk_test_...";
    await Stripe.instance.applySettings();
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<therapist_app.AppState>(
            create: (_) => therapist_app.AppState()),
        ChangeNotifierProvider<AuthState>(create: (_) => AuthState()),
        ChangeNotifierProvider<LanguageState>(create: (_) => LanguageState()),
        ChangeNotifierProvider<SubscriptionState>(
            create: (_) => SubscriptionState()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final languageState = Provider.of<LanguageState>(context);

    return MaterialApp(
      title: 'therapistapp',
      theme: AppTheme.appTheme.copyWith(
        textTheme: GoogleFonts.mulishTextTheme(
          Theme.of(context).textTheme,
        ),
      ),
      debugShowCheckedModeBanner: false,
      locale: languageState.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routes: Routes.route(),
      onGenerateRoute: (settings) => Routes.onGenerateRoute(settings),
      onUnknownRoute: (settings) => Routes.onUnknownRoute(settings),
      initialRoute: "SplashPage",
    );
  }
}
