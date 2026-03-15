// ไฟล์: app_database_stub.dart
// คำอธิบาย: Database stub สำหรับ Web platform (ไม่ใช้ Drift/FFI)
// ผู้เขียน: Logical Fallacy Detector Team

// Stub class สำหรับ Web - ไม่มี implementation จริง
class AppDatabase {
  /// Constructor
  AppDatabase();
  
  /// Close database (stub)
  Future<void> close() async {}
}

/// Stub class สำหรับ FallacyRecord
class FallacyRecord {
  final String id;
  final String originalText;
  final String fallacyType;
  final String explanation;
  final DateTime createdAt;

  FallacyRecord({
    required this.id,
    required this.originalText,
    required this.fallacyType,
    required this.explanation,
    required this.createdAt,
  });
}

/// Stub class สำหรับ FallacyRecordsCompanion
class FallacyRecordsCompanion {
  final Value<String> id;
  final Value<String> originalText;
  final Value<String> fallacyType;
  final Value<String> explanation;
  final Value<DateTime> createdAt;

  FallacyRecordsCompanion({
    required this.id,
    required this.originalText,
    required this.fallacyType,
    required this.explanation,
    required this.createdAt,
  });
}

/// Stub class สำหรับ Value
class Value<T> {
  final T value;
  Value(this.value);
}