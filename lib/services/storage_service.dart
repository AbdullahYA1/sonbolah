import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  static const String _keyReminderDay = 'reminder_day';
  static const String _keyReminderTime = 'reminder_time';
  static const String _keyReminderActive = 'reminder_active';
  static const String _keyAthkarReminderActive = 'athkar_reminder_active';
  static const String _keyLanguage = 'language';
  static const String _keyUserName = 'user_name';
  static const String _keyIsFirstTime = 'is_first_time';

  SharedPreferences? _prefs;

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Save reminder settings
  Future<void> saveReminderSettings({
    required String day,
    required String time,
    required bool active,
  }) async {
    await _prefs?.setString(_keyReminderDay, day);
    await _prefs?.setString(_keyReminderTime, time);
    await _prefs?.setBool(_keyReminderActive, active);
  }

  // Get reminder day
  String getReminderDay() {
    return _prefs?.getString(_keyReminderDay) ?? 'السبت';
  }

  // Get reminder time
  String getReminderTime() {
    return _prefs?.getString(_keyReminderTime) ?? '09:00 م';
  }

  // Get reminder active status
  bool isReminderActive() {
    return _prefs?.getBool(_keyReminderActive) ?? true;
  }

  // Save athkar reminder status
  Future<void> saveAthkarReminderActive(bool active) async {
    await _prefs?.setBool(_keyAthkarReminderActive, active);
  }

  // Get athkar reminder active status
  bool isAthkarReminderActive() {
    return _prefs?.getBool(_keyAthkarReminderActive) ?? false;
  }

  // Save language preference
  Future<void> saveLanguage(String languageCode) async {
    await _prefs?.setString(_keyLanguage, languageCode);
  }

  // Get language preference (default: Arabic)
  String getLanguage() {
    return _prefs?.getString(_keyLanguage) ?? 'ar';
  }

  // Save user name
  Future<void> saveUserName(String name) async {
    await _prefs?.setString(_keyUserName, name);
    await _prefs?.setBool(_keyIsFirstTime, false);
  }

  // Get user name
  String? getUserName() {
    return _prefs?.getString(_keyUserName);
  }

  // Check if first time user
  bool isFirstTimeUser() {
    return _prefs?.getBool(_keyIsFirstTime) ?? true;
  }

  // Get all settings as a map
  Map<String, dynamic> getAllSettings() {
    return {
      'day': getReminderDay(),
      'time': getReminderTime(),
      'active': isReminderActive(),
      'athkarActive': isAthkarReminderActive(),
      'language': getLanguage(),
      'userName': getUserName(),
    };
  }
}
