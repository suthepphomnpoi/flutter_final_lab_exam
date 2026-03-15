// ไฟล์: app_database.dart
// คำอธิบาย: กำหนด Drift Database สำหรับแอป
// ผู้เขียน: Logical Fallacy Detector Team

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/fallacy_records_table.dart';

part 'app_database.g.dart';

/// Drift Database สำหรับแอป Logical Fallacy Detector
@DriftDatabase(tables: [FallacyRecords])
class AppDatabase extends _$AppDatabase {
  /// Constructor
  AppDatabase() : super(_openConnection());

  /// Constructor สำหรับ testing
  AppDatabase.forTesting(NativeDatabase db) : super(db);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        // สร้างตารางทั้งหมด
        await m.createAll();
        print('สร้างตารางฐานข้อมูลสำเร็จ');
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // จัดการการอัพเกรดฐานข้อมูลในอนาคต
        print('อัพเกรดฐานข้อมูลจากเวอร์ชัน $from เป็น $to');
      },
      beforeOpen: (details) async {
        // เปิดใช้งาน foreign keys (ถ้าต้องการ)
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }

  /// ล้างข้อมูลทั้งหมด (สำหรับ testing หรือ reset)
  Future<void> clearAllTables() async {
    await delete(fallacyRecords).go();
    print('ล้างข้อมูลทั้งหมดสำเร็จ');
  }
}

/// เปิดการเชื่อมต่อฐานข้อมูล
LazyDatabase _openConnection() {
  // LazyDatabase จะเปิดการเชื่อมต่อเมื่อต้องการใช้งาน
  return LazyDatabase(() async {
    // หา path สำหรับเก็บฐานข้อมูล
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'fallacy_detector.db'));
    
    print('ฐานข้อมูลอยู่ที่: ${file.path}');
    
    // สร้าง NativeDatabase
    return NativeDatabase.createInBackground(file);
  });
}