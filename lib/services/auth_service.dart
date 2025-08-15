import 'package:shared_preferences/shared_preferences.dart';
import '../db/database_helper.dart';

class AuthService {
  static final AuthService instance = AuthService._internal();
  AuthService._internal();

  static const int sessionDuration = 24 * 60 * 60 * 1000; // 24 hours in ms

  /// Register a new user
  Future<bool> register(String username, String password) async {
    try {
      await DatabaseHelper.instance.insertUser(username, password);
      return true;
    } catch (e) {
      return false; // username exists
    }
  }

  /// Login user and store session
  Future<bool> login(String username, String password) async {
    final user = await DatabaseHelper.instance.getUser(username, password);
    if (user != null) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('username', username);
      await prefs.setInt('loginTime', DateTime.now().millisecondsSinceEpoch);
      return true;
    }
    return false;
  }

  /// Check if user is logged in and session valid
  Future<bool> isLoggedIn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    if (!isLoggedIn) return false;

    int? loginTime = prefs.getInt('loginTime');
    if (loginTime == null) return false;

    int currentTime = DateTime.now().millisecondsSinceEpoch;
    if ((currentTime - loginTime) > sessionDuration) {
      await logout(); // Expire session
      return false;
    }

    return true;
  }

  /// Get current username
  Future<String?> getUsername() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('username');
  }

  /// Logout user
  Future<void> logout() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
