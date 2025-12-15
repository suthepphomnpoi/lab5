import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthService {
  static const String _credentialsKey = 'user_credentials';
  static const String _rememberMeKey = 'remember_me';

  // บันทึก credentials ลง JSON file
  static Future<void> saveCredentials(String email, String password) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/credentials.json');
      
      final credentials = {
        'email': email,
        'password': password,
        'savedAt': DateTime.now().toIso8601String(),
      };
      
      await file.writeAsString(jsonEncode(credentials));
      
      // บันทึกใน SharedPreferences ด้วย
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_credentialsKey, jsonEncode(credentials));
    } catch (e) {
      print('Error saving credentials: $e');
    }
  }

  // โหลด credentials จาก JSON file
  static Future<Map<String, String>?> loadCredentials() async {
    try {
      // ลองโหลดจาก SharedPreferences ก่อน
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_credentialsKey);
      
      if (stored != null) {
        final json = jsonDecode(stored);
        return {
          'email': json['email'] ?? '',
          'password': json['password'] ?? '',
        };
      }
      
      // ถ้าไม่มีใน SharedPreferences ลองโหลดจากไฟล์
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/credentials.json');
      
      if (await file.exists()) {
        final content = await file.readAsString();
        final json = jsonDecode(content);
        return {
          'email': json['email'] ?? '',
          'password': json['password'] ?? '',
        };
      }
    } catch (e) {
      print('Error loading credentials: $e');
    }
    return null;
  }

  // ลบ credentials
  static Future<void> clearCredentials() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_credentialsKey);
      
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/credentials.json');
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Error clearing credentials: $e');
    }
  }

  // บันทึกสถานะ Remember Me
  static Future<void> setRememberMe(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberMeKey, value);
  }

  // โหลดสถานะ Remember Me
  static Future<bool> getRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_rememberMeKey) ?? false;
  }

  // บันทึก User ที่ login
  static Future<void> saveLoggedInUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('logged_in_user', jsonEncode({
      'name': user.name,
      'email': user.email,
      'phone': user.phone,
    }));
  }

  // โหลด User ที่ login
  static Future<User?> getLoggedInUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString('logged_in_user');
      if (stored != null) {
        final json = jsonDecode(stored);
        return User(
          name: json['name'],
          email: json['email'],
          phone: json['phone'],
        );
      }
    } catch (e) {
      print('Error getting logged in user: $e');
    }
    return null;
  }

  // Logout
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('logged_in_user');
  }
}
