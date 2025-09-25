import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  String get main_slider1_title;
  String get main_slider1_desc;
  String get main_slider2_title;
  String get main_slider2_desc;
  String get main_slider3_title;
  String get main_slider3_desc;

  String get learn_more1_title;
  String get learn_more1_desc;
  String get learn_more2_title;
  String get learn_more2_desc;
  String get learn_more3_title;
  String get learn_more3_desc;

  String get subs_basic;
  String get subs_premium;
  String get subs_enhanced;
  String get subs_unlimited;
  String get subs_voice;
  String get subs_mood;
  String get subs_sentiment;
  String get subs_contextual;
  String get subs_wellness;
  String get subs_group;
  String get subs_journal;
  String get subs_calm;
  String get subs_mediation;
  String get subs_exercise;

  String get personalized_tools_title;
  String get personalized_tools_desc;
  String get ptools_journal;
  String get ptools_journal_desc;
  String get ptools_calm;
  String get ptools_calm_desc;
  String get ptools_mediation;
  String get ptools_mediation_desc;
  String get ptools_exercise;
  String get ptools_exercise_desc;

  String get fun_total_users;
  String get fun_therapy_sessions;
  String get fun_happy;
  String get fun_experience;
  String get fun_available;
  String get fun_satisfaction;

  String get advanced_ai_title;
  String get advanced_ai_desc;
  String get ai_voice;
  String get ai_voice_desc;
  String get ai_mood;
  String get ai_mood_desc;
  String get ai_sentiment;
  String get ai_sentiment_desc;
  String get ai_contextual;
  String get ai_contextual_desc;
  String get ai_wellness;
  String get ai_wellness_desc;
  String get ai_group;
  String get ai_group_desc;

  String get our_services;
  String get our_services_desc;
  String get get_started;
  String get contact_us;
  String get name;
  String get email;
  String get message;
  String get send_message;

  String get progress_chart_title;
  String get stress_levels;
  String get negative_thoughts_reduction;
  String get positive_thoughts_increase;

  String get news1_title;
  String get news1_desc;
  String get news1_footer;
  String get news2_title;
  String get news2_desc;
  String get news2_footer;
  String get news3_title;
  String get news3_desc;
  String get news3_footer;

  String get no_message_found;
  String get start_with_message;
  String get chatting;
  String get feel_free_chat;

  String get profile;
  String get profile_subtitle;
  String get verified;
  String get not_verified;
  String get followers;
  String get following;
  String get setting_privacy;
  String get account;
  String get notification;
  String get general;
  String get display_sound;
  String get data_usage;
  String get accessbility;
  String get proxy;
  String get about_therapist;
  String get setting_footer_message;
  String get help_center;
  String get logout;
  String get read_more;
  String get login_and_security;
  String get user_name;
  String get phone;
  String get email_address;
  String get password;
  String get security;
  String get data_permission;
  String get country;
  String get apps_sessions;
  String get verify_email;
  String get email_verified_message;
  String get email_verified_subtitle;
  String get verify_email_main;
  String get verify_email_desc;
  String get verification_email_sent;
  String get send_verify_email;
  String get filters;
  String get quality_filter;
  String get quality_filter_subtitle;
  String get advanced_filter;
  String get muted_word;
  String get preferences;
  String get unread_notification_count;
  String get unread_notification_count_subtitle;
  String get push_notifications;
  String get sms_notifications;
  String get email_notifications;
  String get email_notifications_subtitle;
  String get data_saver;
  String get data_saver_subtitle;
  String get images;
  String get high_quality_images;
  String get high_quality_images_subtitle;
  String get high_quality_images_desc;
  String get video;
  String get high_quality_video;
  String get high_quality_video_subtitle;
  String get high_quality_video_desc;
  String get video_autoplay;
  String get wifi_only;
  String get video_autoplay_desc;
  String get data_sync;
  String get sync_data;
  String get sync_interval;
  String get daily;
  String get data_usage_desc;
  String get enable_http_proxy;
  String get enable_http_proxy_subtitle;
  String get proxy_host;
  String get proxy_host_subtitle;
  String get proxy_port;
  String get proxy_port_subtitle;
  String get about_therapist_app;
  String get help;
  String get help_centre;
  String get legal;
  String get terms_service;
  String get privacy_policy;
  String get cookie_use;
  String get legal_notices;
  String get therapist_chatbot_app;
  String get developer;
  String get signin;
  String get enter_email;
  String get enter_password;
  String get forget_password;
  String get not_have_account;
  String get signup;
  String get signup_name;
  String get confirm_password;
  String get have_account;
  String get submit;
  String get forget_password_title;
  String get forget_password_desc;
  String get unable_to_login;
  String get please_enter_name;
  String get name_length_cannot_exceed;
  String get please_fill_form_carefully;
  String get password_and_confrim_missmatch;
  String get anxiety_title;
  String get anxiety_desc;
  String get anxiety_text;
  String get depression_title;
  String get depression_desc;
  String get depression_text;
  String get stress_title;
  String get stress_desc;
  String get stress_text;
  String get tools;
  String get fun_facts;
  String get subscription;
  String get pro_ai;
  String get price;
  String get month;
  String get enter_card_detail;
  String get card_number;
  String get expire_date;
  String get please_fill_details;
  String get payment_proceed;
  String get error;
  String get ok;
  String get payment_confirmation;
  String get payment_confirmation_desc_former;
  String get payment_confirmation_desc_later;
  String get cancel;
  String get confirm_payment;
  String get payment_successful;
  String get payment_successful_desc_former;
  String get payment_successful_desc_later;
  String get did_you_know;
  String get terms_title;
  String get terms_context1;
  String get terms_context2;
  String get terms_context3;
  String get terms_button;
  String get how_to_treat;
  String get chat;
  String get subscriptionResponse;
  String get limit;
  String get subscription_required;
  String get payment_failed;
  String get payment_failed_desc;
  String get upgrade_plan;
  String get upgrade_plan_desc;
  String get contact_successful;
  String get thanks_for_contacting_us;

  String get message_login_success;
  String get message_welcome_back;
  String get message_login_failed;
  String get message_invalid_credentials;
  String get message_auto_login_successful;
  String get message_signup_successful;
  String get message_welcome;
  String get message_signup_failed;
  String get message_signup_failed_desc;
  String get message_update_successful;
  String get message_user_name_update_successful;
  String get message_user_name_update_failed;
  String get message_update_failed;
  String get message_update_user_phone_successful;
  String get message_update_user_phone_failed;
  String get message_update_user_eamil_successful;
  String get message_update_user_eamil_failed;
  String get message_update_user_password_successful;
  String get message_update_user_password_failed;
  String get message_update_user_location_successful;
  String get message_update_user_location_failed;
  String get message_password_reset_link_sent;
  String get message_password_reset_link_sent_desc;
  String get message_password_reset_link_failed;
  String get message_password_reset_link_failed_desc;
  String get message_verification_email_sent;
  String get message_please_check_email_box;
  String get current_plan;
  String get enter_verification_code;
  String get please_enter_code;
  String get invalid_verification_code;
  String get message_password_reset_successful;
  String get message_password_reset_successful_desc;
  String get message_password_reset_failed;
  String get message_password_reset_failed_desc;
  String get verify;
  String get enter_reset_code;
  String get enter_new_password;
  String get reset_password;
  String get enter_code_sent_to_email_and_your_new_password;
  String get check_your_email_for_the_reset_code;
  String get email_field_cannot_be_empty;
  String get please_enter_valid_email_address;
  String get code_and_new_password_cannot_be_empty;
  String get email_verification_failed;
  String get please_enter_email;
  String get please_enter_password;
  String get password_must_be_at_least_8_chars;
  String get failed_to_load_funfacts;
  String get no_funfacts_available;
  String get edit;
  String get enter_new;
  String get enter_current_password;
  String get save;
  String get edit_email;
  String get enter_new_email;
  String get change_password;
  String get failed_to_load_about_info;
  String get no_about_info_available;
  String get key_features;
  String get version;
  String get contact_email;
  String get registered_users;
  String get active_subscriptions;
  String get therapy_sessions;
  String get days_online;
  String get signups_7_days;
  String get available_hours;
  String get failed_to_send_message;
  String get failed_to_load_subscription;
  String get limit_reached;
  String get limit_message;
  String get wathc_ad_continue;
  String get ad_watched_continue_chat;
  String get ad_failed_to_load;
  String get daily_ad_limit_reached;
  String get bonus_messages_1;
  String get bonus_messages_2;
  String get bonus_messages_3;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
        'en',
        'es',
      ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
