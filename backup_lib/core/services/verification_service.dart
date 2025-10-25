import 'package:shared_preferences/shared_preferences.dart';

class VerificationService {
  static const String _verifiedKey = 'is_verified';

  static Future<bool> get isVerified async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_verifiedKey) ?? false;
  }

  static Future<void> setVerified(bool verified) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_verifiedKey, verified);
  }

  static Future<bool> verifyPhoto() async {
    // Mock verification process - later integrate with actual API
    await Future.delayed(const Duration(seconds: 2));
    await setVerified(true);
    return true;
  }

}