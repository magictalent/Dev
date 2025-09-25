import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:therapistapp/helper/constant.dart';
import 'package:therapistapp/helper/enum.dart';
import 'package:therapistapp/helper/shared_prefrence_helper.dart';
import 'package:therapistapp/helper/utility.dart';
import 'package:therapistapp/model/user.dart';
import 'package:therapistapp/ui/page/common/locator.dart';
import 'appState.dart';
import 'subscriptionState.dart';
import 'package:therapistapp/l10n/app_localizations.dart';
import 'package:provider/provider.dart';

class AuthState extends AppState {
  AuthStatus authStatus = AuthStatus.NOT_DETERMINED;
  bool isSignInWithGoogle = false;
  late String userId;
  UserModel? _userModel;

  UserModel? get userModel => _userModel;

  UserModel? get profileUserModel => _userModel;

  void logoutCallback(BuildContext context) async {
    authStatus = AuthStatus.NOT_LOGGED_IN;
    userId = '';
    _userModel = null;
    notifyListeners();
    await getIt<SharedPreferenceHelper>().clearPreferenceValues();

    // Ensure user is redirected only if they are still in the app
    if (Navigator.canPop(context)) {
      Navigator.of(context).pushReplacementNamed('/LoginScreen');
    }
  }

  void setUserLanguage(bool isEnglish) {
    if (_userModel != null) {
      _userModel = _userModel!.copyWith(isEnglish: isEnglish);
      notifyListeners();
    }
  }

  /// Alter select auth method, login and sign up page
  void openSignUpPage() {
    authStatus = AuthStatus.NOT_LOGGED_IN;
    userId = '';
    notifyListeners();
  }

  bool get isLoggedIn {
    return authStatus == AuthStatus.LOGGED_IN &&
        _userModel != null &&
        userId.isNotEmpty;
  }

  /// Verify user's credentials for login
  Future<String?> signIn(String email, String password,
      {required BuildContext context}) async {
    try {
      isBusy = true;
      final response = await http.post(
        Uri.parse('${Constants.serverUrl}/auth/token'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'email': email,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final fcmToken = data['access_token'];
        final userName = data['user_name'];
        userId = data['user_id'].toString();
        final userBio = data['user_bio'];
        final userLocation = data['user_location'];
        final isVerified = data['is_verified'];
        final phone = data['user_phone'];
        final freeEnded = data['user_free_ended'];
        final isEnglish = data['is_english'];

        _userModel = UserModel(
          userId: userId,
          userName: userName,
          email: email,
          fcmToken: fcmToken,
          displayName: userName,
          bio: userBio,
          location: userLocation,
          isVerified: isVerified,
          contact: phone,
          freeEnded: freeEnded,
          isEnglish: isEnglish,
        );

        await Provider.of<SubscriptionState>(context, listen: false)
            .getSubscriptionDetails(context, userId, fcmToken);

        authStatus = AuthStatus.LOGGED_IN;
        notifyListeners();
        return fcmToken;
      } else {
        Utility.customSnackBar(
            context, AppLocalizations.of(context).message_invalid_credentials);
        return null;
      }
    } catch (error) {
      Utility.customSnackBar(context, error.toString());
      return null;
    } finally {
      isBusy = false;
    }
  }

  Future<String?> loginJwt(String token,
      {required BuildContext context}) async {
    try {
      isBusy = true;
      final response = await http.post(
        Uri.parse('${Constants.serverUrl}/auth/auto-token'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'token': token,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final fcmToken = data['access_token'];
        final userName = data['user_name'];
        final email = data['email'];
        userId = data['user_id'].toString();
        final userBio = data['user_bio'];
        final userLocation = data['user_location'];
        final isVerified = data['is_verified'];
        final phone = data['user_phone'];
        final freeEnded = data['user_free_ended'];
        final isEnglish = data['is_english'];
        _userModel = UserModel(
          userId: userId,
          userName: userName,
          email: email,
          fcmToken: fcmToken,
          displayName: userName,
          bio: userBio,
          location: userLocation,
          isVerified: isVerified,
          contact: phone,
          freeEnded: freeEnded,
          isEnglish: isEnglish,
        );
        await Provider.of<SubscriptionState>(context, listen: false)
            .getSubscriptionDetails(context, userId, fcmToken);

        authStatus = AuthStatus.LOGGED_IN;
        return fcmToken;
      } else {
        return null;
      }
    } catch (error) {
      return null;
    } finally {
      isBusy = false;
    }
  }

  /// Create new user's profile in db
  Future<bool?> signUp(
      {required BuildContext context,
      required String password,
      required String username,
      required String email}) async {
    try {
      isBusy = true;
      final response = await http.post(
        Uri.parse('${Constants.serverUrl}/auth/register'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'email': email,
          'password': password,
          'username': username,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final fcmToken = data['access_token'];
        final userName = data['user_name'];
        userId = data['user_id'].toString();
        final userBio = data['user_bio'];
        final userLocation = data['user_location'];
        final isVerified = data['is_verified'];
        final phone = data['user_phone'];
        final freeEnded = data['user_free_ended'];
        final isEnglish = data['is_english'];
        _userModel = UserModel(
          userId: userId,
          userName: userName,
          email: email,
          fcmToken: fcmToken,
          displayName: userName,
          bio: userBio,
          location: userLocation,
          isVerified: isVerified,
          contact: phone,
          freeEnded: freeEnded,
          isEnglish: isEnglish,
        );
        await Provider.of<SubscriptionState>(context, listen: false)
            .getSubscriptionDetails(context, userId, fcmToken);

        // authStatus = AuthStatus.LOGGED_IN;
        Utility.customSnackBar(
            context,
            AppLocalizations.of(context).message_welcome +
                (_userModel!.userName ?? "") +
                "!",
            success: true);
        notifyListeners();
        return true;
      } else {
        Utility.customSnackBar(
            context, AppLocalizations.of(context).message_signup_failed_desc);
        return false;
      }
    } catch (error) {
      Utility.customSnackBar(context, error.toString());
      return false;
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> verifyEmail({
    required String email,
    required String code,
  }) async {
    final response = await http.post(
      Uri.parse('${Constants.serverUrl}/auth/verify-email'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'email': email, 'code': code}),
    );
    return response.statusCode == 200;
  }

  /// Update userName in db
  Future<String?> updateUserName(
      {required BuildContext context,
      required String token,
      required String password,
      required String newUsername}) async {
    try {
      isBusy = true;
      final response = await http.post(
        Uri.parse('${Constants.serverUrl}/auth/user/update_username'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'token': token,
          'password': password,
          'username': newUsername,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newUserName = data['user_name'];
        _userModel = _userModel?.copyWith(
          userName: newUserName,
          displayName: newUserName,
        );
        Utility.customSnackBar(context,
            AppLocalizations.of(context).message_user_name_update_successful,
            success: true);
        notifyListeners();
        return newUserName;
      } else {
        Utility.customSnackBar(context,
            AppLocalizations.of(context).message_user_name_update_failed);
        return null;
      }
    } catch (error) {
      Utility.customSnackBar(context, error.toString());
      return null;
    } finally {
      isBusy = false;
    }
  }

  /// Update userPhone in db
  Future<String?> updatePhone(
      {required BuildContext context,
      required String token,
      required String password,
      required String newPhone}) async {
    try {
      isBusy = true;
      final response = await http.post(
        Uri.parse('${Constants.serverUrl}/auth/user/update_phone'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'token': token,
          'password': password,
          'phone': newPhone,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newPhone = data['user_phone'];
        _userModel = _userModel?.copyWith(
          contact: newPhone,
        );
        Utility.customSnackBar(context,
            AppLocalizations.of(context).message_update_user_phone_successful,
            success: true);
        notifyListeners();
        return newPhone;
      } else {
        Utility.customSnackBar(context,
            AppLocalizations.of(context).message_update_user_phone_failed);
        return null;
      }
    } catch (error) {
      Utility.customSnackBar(context, error.toString());
      return null;
    } finally {
      isBusy = false;
    }
  }

  /// Update userEmail in db
  Future<String?> updateUserEmail(
      {required BuildContext context,
      required String token,
      required String password,
      required String newEmail}) async {
    try {
      isBusy = true;
      final response = await http.post(
        Uri.parse('${Constants.serverUrl}/auth/user/update_email'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'token': token,
          'password': password,
          'email': newEmail,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newEmail = data['user_email'];
        _userModel = _userModel?.copyWith(
          email: newEmail,
        );
        Utility.customSnackBar(context,
            AppLocalizations.of(context).message_update_user_eamil_successful,
            success: true);
        notifyListeners();
        return newEmail;
      } else {
        Utility.customSnackBar(context,
            AppLocalizations.of(context).message_update_user_eamil_failed);
        return null;
      }
    } catch (error) {
      Utility.customSnackBar(context, error.toString());
      return null;
    } finally {
      isBusy = false;
    }
  }

  /// Update userPassword in db
  Future<String?> updateUserPassword(
      {required BuildContext context,
      required String token,
      required String password,
      required String newPassword}) async {
    try {
      isBusy = true;
      final response = await http.post(
        Uri.parse('${Constants.serverUrl}/auth/user/update_password'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'token': token,
          'password': password,
          'new_password': newPassword,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final message = data['message'];

        if (message == 'Password updated successfully') {
          Utility.customSnackBar(
              context,
              AppLocalizations.of(context)
                  .message_update_user_password_successful,
              success: true);
          notifyListeners();
          return message;
        } else {
          Utility.customSnackBar(context,
              AppLocalizations.of(context).message_update_user_password_failed);
          notifyListeners();
          return null;
        }
      } else {
        Utility.customSnackBar(context,
            AppLocalizations.of(context).message_update_user_password_failed);
        return null;
      }
    } catch (error) {
      Utility.customSnackBar(context, error.toString());
      return null;
    } finally {
      isBusy = false;
    }
  }

  /// Update userLocation in db
  Future<String?> updateUserLocation(
      {required BuildContext context,
      required String token,
      required String password,
      required String newLocation}) async {
    try {
      isBusy = true;
      final response = await http.post(
        Uri.parse('${Constants.serverUrl}/auth/user/update_location'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'token': token,
          'password': password,
          'new_location': newLocation,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final newLocation = data['user_location'];
        _userModel = _userModel?.copyWith(
          location: newLocation,
        );
        Utility.customSnackBar(
            context,
            AppLocalizations.of(context)
                .message_update_user_location_successful,
            success: true);
        notifyListeners();
        return newLocation;
      } else {
        Utility.customSnackBar(context,
            AppLocalizations.of(context).message_update_user_location_failed);
        return null;
      }
    } catch (error) {
      Utility.customSnackBar(context, error.toString());
      return null;
    } finally {
      isBusy = false;
    }
  }

  /// Send password reset link to email
  Future<bool> forgetPassword(String email,
      {required BuildContext context}) async {
    try {
      final response = await http.post(
        Uri.parse('${Constants.serverUrl}/auth/forgot_password'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'email': email,
        }),
      );

      if (response.statusCode == 200) {
        Utility.customSnackBar(context,
            AppLocalizations.of(context).message_password_reset_link_sent_desc,
            success: true);
        return true;
      } else {
        Utility.customSnackBar(
            context,
            AppLocalizations.of(context)
                .message_password_reset_link_failed_desc);
        return false;
      }
    } catch (error) {
      Utility.customSnackBar(context, error.toString());
      return false;
    }
  }

  Future<bool> resetPassword({
    required String email,
    required String code,
    required String newPassword,
    required BuildContext context,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${Constants.serverUrl}/auth/reset_password'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'email': email,
          'code': code,
          'new_password': newPassword,
        }),
      );

      if (response.statusCode == 200) {
        Utility.customSnackBar(context,
            AppLocalizations.of(context).message_password_reset_successful_desc,
            success: true);
        return true;
      } else {
        Utility.customSnackBar(context,
            AppLocalizations.of(context).message_password_reset_failed_desc);
        return false;
      }
    } catch (error) {
      Utility.customSnackBar(context, error.toString());
      return false;
    }
  }

  //freeEnded
  Future<void> freeEnded(
      {required BuildContext context, required String token}) async {
    try {
      isBusy = true;
      final response = await http.post(
        Uri.parse('${Constants.serverUrl}/auth/user/free_ended'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{'token': token}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final message = data['message'];
        _userModel = _userModel?.copyWith(freeEnded: true);

        if (message == 'Free ended successfully') {
          print("Free ended successfully!");
          notifyListeners();
        } else {
          print("Free ended failed");
        }
      }
    } catch (error) {
      print(error.toString());
    } finally {
      isBusy = false;
    }
  }
}
