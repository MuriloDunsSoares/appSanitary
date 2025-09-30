import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PaymentService {
  static const String _paymentsKey = 'saved_payments';

  static Future<List<Map<String, dynamic>>> loadPayments() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_paymentsKey);
    if (raw == null) return [];
    return (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
  }

  static Future<void> savePayments(List<Map<String, dynamic>> payments) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_paymentsKey, jsonEncode(payments));
  }
}


