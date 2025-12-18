import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefs {
  SharedPrefs._();

  static SharedPreferences? _prefs;
  static final SharedPrefs _instance = SharedPrefs._();

  factory SharedPrefs() => _instance;

  static Future<SharedPreferences> init() async {
    _prefs = await SharedPreferences.getInstance();
    return _prefs!;
  }

  static Future<bool> setString(String key, String? value) {
    if (value == null) {
      return _prefs!.remove(key);
    }

    return _prefs!.setString(key, value);
  }

  static String? getString(String key) => _prefs!.getString(key);

  static Future<bool> remove(String key) => _prefs!.remove(key);

  static Future<void> reload() => _prefs!.reload();
}
