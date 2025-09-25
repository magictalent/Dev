import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:therapistapp/helper/constant.dart';

class LanguageState with ChangeNotifier {
  bool _isEnglish = false;

  bool get isEnglish => _isEnglish;

  Locale get locale => _isEnglish ? const Locale('en') : const Locale('es');

  Future<void> toggleLanguage() async {
    bool newLanguageState = !_isEnglish;

    try {
      // bool success = await _sendLanguageStateToBackend(newLanguageState);

      _isEnglish = newLanguageState;
      notifyListeners();
    } catch (e) {
      print('Error toggling language: $e');
    }
  }

  Future<bool> _sendLanguageStateToBackend(bool newLanguageState) async {
    try {
      final response = await http.post(
        Uri.parse('${Constants.serverUrl}/auth/update_language'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'is_english': newLanguageState}),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error sending language state to backend: $e');
      return false;
    }
  }

  void initializeLanguageState(bool initialLanguage) {
    _isEnglish = initialLanguage;
    notifyListeners();
  }
}
