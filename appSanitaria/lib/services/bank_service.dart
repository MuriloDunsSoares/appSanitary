import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class BankService {
  static const String _bankKey = 'bank_info';

  static Future<Map<String, dynamic>> loadBankInfo() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_bankKey);
    if (raw == null) return {'bank': '', 'account': '', 'pix': ''};
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  static Future<void> saveBankInfo(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_bankKey, jsonEncode(data));
  }
}


