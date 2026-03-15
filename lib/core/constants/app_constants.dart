// ไฟล์: app_constants.dart
// คำอธิบาย: เก็บค่าคงที่ที่ใช้ทั่วทั้งแอปพลิเคชัน
// ผู้เขียน: Logical Fallacy Detector Team

/// คลาสเก็บค่าคงที่ของแอปพลิเคชัน
class AppConstants {
  // ป้องกันการสร้าง instance
  AppConstants._();

  /// ชื่อแอปพลิเคชัน
  static const String appName = 'Logical Fallacy Detector';

  /// เวอร์ชันของแอป
  static const String appVersion = '1.0.0';

  /// Base URL สำหรับ Gemini API
  static const String geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  /// ความยาวขั้นต่ำของข้อความที่จะวิเคราะห์
  static const int minTextLength = 15;

  /// ความยาวสูงสุดของข้อความที่จะวิเคราะห์
  static const int maxTextLength = 10000;

  /// Cache expiry duration ในวัน
  static const int cacheExpiryDays = 7;

  /// Database name
  static const String databaseName = 'fallacy_detector_db';
}

/// คลาสเก็บค่าคงที่เกี่ยวกับ Route
class RouteConstants {
  RouteConstants._();

  static const String home = '/';
  static const String scanner = '/scanner';
  static const String analysisForm = '/analysis-form';
  static const String result = '/result';
  static const String history = '/history';
  static const String settings = '/settings';
}

/// คลาสเก็บค่าคงที่เกี่ยวกับ Shared Preferences Keys
class SharedPreferencesKeys {
  SharedPreferencesKeys._();

  static const String isDarkMode = 'is_dark_mode';
  static const String languagePreference = 'language_preference';
  static const String isFirstLaunch = 'is_first_launch';
  static const String lastSyncTime = 'last_sync_time';
}

/// คลาสเก็บค่าคงที่เกี่ยวกับ Hive Box Names
class HiveBoxNames {
  HiveBoxNames._();

  static const String fallacyCache = 'fallacy_cache_box';
  static const String settingsBox = 'settings_box';
}