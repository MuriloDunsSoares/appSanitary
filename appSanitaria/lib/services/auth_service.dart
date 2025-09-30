import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_models.dart';

class AuthService {
  static const String _familyKey = 'FamilyUsers';
  static const String _professionalKey = 'ProfessionalUsers';

  static Future<Map<String, dynamic>> registerFamilyUser({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String password,
    required bool termsAccepted,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<dynamic> existing = jsonDecode(prefs.getString(_familyKey) ?? '[]');
      final users = existing.cast<Map<String, dynamic>>();

      final user = FamilyUser(
        fullName: fullName,
        phoneNumber: phoneNumber,
        email: email,
        password: password,
        termsAccepted: termsAccepted,
      );

      users.add(user.toJson());
      await prefs.setString(_familyKey, jsonEncode(users));

      return {'success': true};
    } catch (e) {
      return {'success': false, 'errors': {'general': 'Failed to save user: $e'}};
    }
  }

  static Future<Map<String, dynamic>> registerProfessionalUser({
    required String fullName,
    required String phoneNumber,
    required String email,
    required String password,
    required String education,
    required String certifications,
    required String workExperience,
    required double servicePrice,
    required List<String> documentPaths,
    required bool termsAccepted,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<dynamic> existing = jsonDecode(prefs.getString(_professionalKey) ?? '[]');
      final users = existing.cast<Map<String, dynamic>>();

      final user = ProfessionalUser(
        fullName: fullName,
        phoneNumber: phoneNumber,
        email: email,
        password: password,
        education: education,
        certifications: certifications,
        workExperience: workExperience,
        servicePrice: servicePrice,
        documentPaths: documentPaths,
        termsAccepted: termsAccepted,
      );

      users.add(user.toJson());
      await prefs.setString(_professionalKey, jsonEncode(users));

      return {'success': true};
    } catch (e) {
      return {'success': false, 'errors': {'general': 'Failed to save user: $e'}};
    }
  }
}


