import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesService {
  // Static instance
  static final SharedPreferencesService _instance =
      SharedPreferencesService._internal();

  // SharedPreferences instance
  static SharedPreferences? _preferences;

  // Public factory constructor
  factory SharedPreferencesService() {
    return _instance;
  }

  // Private constructor
  SharedPreferencesService._internal();

  // Clear all values
  static Future<void> clear() async {
    await _preferences?.clear();
  }

  // Get a boolean value
  static bool? getBool(String key) {
    return _preferences?.getBool(key);
  }

  // Get a double value
  static double? getDouble(String key) {
    return _preferences?.getDouble(key);
  }

  // Get an integer value
  static int? getInt(String key) {
    return _preferences?.getInt(key);
  }

  // Get a string value
  static String? getString(String key) {
    return _preferences?.getString(key);
  }

  // Initialize SharedPreferences
  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  // Remove a value
  static Future<void> remove(String key) async {
    await _preferences?.remove(key);
  }

  // Set a boolean value
  static Future<void> setBool(String key, bool value) async {
    await _preferences?.setBool(key, value);
  }

  // Set a double value
  static Future<void> setDouble(String key, double value) async {
    await _preferences?.setDouble(key, value);
  }

  // Set an integer value
  static Future<void> setInt(String key, int value) async {
    await _preferences?.setInt(key, value);
  }

  // Set a string value
  static Future<void> setString(String key, String value) async {
    await _preferences?.setString(key, value);
  }
}
