import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _settingsKey = 'user_settings';
  static const String _passwordKey = 'account_password';

  static Future<Map<String, dynamic>> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null) {
      return {
        'name': '',
        'email': '',
        'phone': '',
        'push': true,
        'emailAlerts': true,
        'sms': false,
      };
    }
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  static Future<void> saveSettings(Map<String, dynamic> settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings));
  }

  static Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_passwordKey) ?? '';
    if (stored.isNotEmpty && stored != currentPassword) {
      return false;
    }
    await prefs.setString(_passwordKey, newPassword);
    return true;
  }
}


