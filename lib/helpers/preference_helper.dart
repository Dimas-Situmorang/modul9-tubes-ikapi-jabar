import 'package:shared_preferences/shared_preferences.dart';

class PreferenceHelper {
  static const String themeKey = 'tema_gelap';

  Future<bool> readDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(themeKey) ?? false;
  }

  Future<void> saveDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(themeKey, value);
  }
}
