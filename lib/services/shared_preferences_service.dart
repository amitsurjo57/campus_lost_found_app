import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesService {
  static final String _userKey = "user";

  static Future<void> saveUserEmail({required String userEmail}) async {
    final SharedPreferences sharedPreferences =
        await SharedPreferences.getInstance();

    await sharedPreferences.setString(_userKey, userEmail);
  }

  static Future<String?> getUserEmail() async {
    final SharedPreferences sharedPreferences =
        await SharedPreferences.getInstance();

    String? email = sharedPreferences.getString(_userKey);

    return email;
  }

  static void clearData() async {
    final SharedPreferences sharedPreferences =
        await SharedPreferences.getInstance();

    sharedPreferences.clear();
  }
}
