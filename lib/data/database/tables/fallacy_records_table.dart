// ไฟล์: fallacy_records_table.dart
// คำอธิบาย: กำหนดตาราง fallacy_records สำหรับ Drift Database
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:drift/drift.dart';

/// ตารางเก็บประวัติการวิเคราะห์ Fallacy
class FallacyRecords extends Table {
  /// ID ของการวิเคราะห์ (UUID)
  TextColumn get id => text()();

  /// ข้อความต้นฉบับ
  TextColumn get originalText => text()();

  /// มี Fallacy หรือไม่
  BoolColumn get hasFallacy => boolean().withDefault(const Constant(false))();

  /// ประเภทของ Fallacy
  TextColumn get fallacyType => text().withDefault(const Constant('unknown'))();

  /// คำอธิบายผลการวิเคราะห์
  TextColumn get explanation => text()();

  /// ระดับความรุนแรง (normal, mild, moderate, severe)
  TextColumn get severity => text().withDefault(const Constant('normal'))();

  /// คะแนนความมั่นใจ (0.0 - 1.0)
  RealColumn get confidence => real().withDefault(const Constant(1.0))();

  /// วันเวลาที่สร้าง
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Primary Key
  @override
  Set<Column> get primaryKey => {id};
}