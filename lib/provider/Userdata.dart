import 'package:shared_preferences/shared_preferences.dart';

class UserData {
  static const _keyName = 'name';
  static const _keyEmail = 'email';
  static const _keyEnrollment = 'enrollmentNumber';
  static const _keyBranch = 'branch';
  static const _keyYear = 'year';
  static const _keyAvatarUrl = 'avatarUrl';

  static Future<void> saveUserData({
    required String name,
    required String email,
    required String enrollmentNumber,
    required String branch,
    required String year,
    String? avatarUrl,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, name.isNotEmpty ? name : 'No Name');
    await prefs.setString(_keyEmail, email);
    await prefs.setString(_keyEnrollment, enrollmentNumber.isNotEmpty ? enrollmentNumber : '000000');
    await prefs.setString(_keyBranch, branch);
    await prefs.setString(_keyYear, year);
    if (avatarUrl != null) await prefs.setString(_keyAvatarUrl, avatarUrl);
  }

  static Future<Map<String, dynamic>> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString(_keyName) ?? 'No Name',
      'email': prefs.getString(_keyEmail) ?? '',
      'enrollmentNumber': prefs.getString(_keyEnrollment) ?? '000000',
      'branch': prefs.getString(_keyBranch) ?? 'Computer Science (CSE)',
      'year': prefs.getString(_keyYear) ?? 'First Year',
      'avatarUrl': prefs.getString(_keyAvatarUrl) ?? '',
    };
  }

  static Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyName);
    await prefs.remove(_keyEmail);
    await prefs.remove(_keyEnrollment);
    await prefs.remove(_keyBranch);
    await prefs.remove(_keyYear);
    await prefs.remove(_keyAvatarUrl);
  }
}

