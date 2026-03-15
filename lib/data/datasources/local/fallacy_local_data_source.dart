// ไฟล์: fallacy_local_data_source.dart
// คำอธิบาย: Local Data Source สำหรับจัดการข้อมูลในเครื่อง
// ใช้ Drift สำหรับ History (ฐานข้อมูลหลัก) และ Hive สำหรับ Caching
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:drift/drift.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/errors/exceptions.dart';
import '../../database/app_database.dart';

/// Model สำหรับข้อมูลการวิเคราะห์ (ใช้กับ Drift Database)
class FallacyRecordModel {
  final String id;
  final String originalText;
  final bool hasFallacy;
  final String fallacyType;
  final String explanation;
  final String severity;
  final double confidence;
  final DateTime createdAt;

  FallacyRecordModel({
    required this.id,
    required this.originalText,
    this.hasFallacy = false,
    this.fallacyType = 'unknown',
    required this.explanation,
    this.severity = 'normal',
    this.confidence = 0.8,
    required this.createdAt,
  });
}

/// Model สำหรับข้อมูลในแคช (ใช้กับ Hive)
class CachedFallacyModel {
  final String id;
  final String originalText;
  final bool hasFallacy;
  final String fallacyType;
  final String explanation;
  final String severity;
  final DateTime analyzedAt;
  final double confidence;
  final DateTime cachedAt;

  CachedFallacyModel({
    required this.id,
    required this.originalText,
    required this.hasFallacy,
    required this.fallacyType,
    required this.explanation,
    required this.severity,
    required this.analyzedAt,
    required this.confidence,
    required this.cachedAt,
  });

  /// แปลงเป็น JSON สำหรับเก็บใน Hive
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'originalText': originalText,
      'hasFallacy': hasFallacy,
      'fallacyType': fallacyType,
      'explanation': explanation,
      'severity': severity,
      'analyzedAt': analyzedAt.toIso8601String(),
      'confidence': confidence,
      'cachedAt': cachedAt.toIso8601String(),
    };
  }

  /// สร้างจาก JSON
  factory CachedFallacyModel.fromJson(Map<String, dynamic> json) {
    return CachedFallacyModel(
      id: json['id'] as String,
      originalText: json['originalText'] as String,
      hasFallacy: json['hasFallacy'] as bool,
      fallacyType: json['fallacyType'] as String,
      explanation: json['explanation'] as String,
      severity: json['severity'] as String,
      analyzedAt: DateTime.parse(json['analyzedAt'] as String),
      confidence: (json['confidence'] as num).toDouble(),
      cachedAt: DateTime.parse(json['cachedAt'] as String),
    );
  }
}

/// Local Data Source สำหรับจัดการข้อมูลในเครื่อง
abstract class FallacyLocalDataSource {
  /// ดึงประวัติการวิเคราะห์จากฐานข้อมูล Drift
  Future<List<FallacyRecordModel>> getHistory();

  /// ดึงผลการวิเคราะห์ตาม ID จากฐานข้อมูล Drift
  Future<FallacyRecordModel> getAnalysisById(String id);

  /// บันทึกผลการวิเคราะห์ลงฐานข้อมูล Drift
  Future<void> saveAnalysis(FallacyRecordModel record);

  /// ลบผลการวิเคราะห์จากฐานข้อมูล Drift
  Future<void> deleteAnalysis(String id);

  /// ตรวจสอบข้อมูลในแคช Hive
  Future<CachedFallacyModel?> getCachedAnalysis(String textHash);

  /// บันทึกลงแคช Hive
  Future<void> cacheAnalysis(String textHash, CachedFallacyModel model);

  /// ล้างแคช Hive ทั้งหมด
  Future<void> clearCache();
}

/// Implementation ของ FallacyLocalDataSource
/// ใช้ Drift (SQLite) สำหรับเก็บประวัติหลัก
/// ใช้ Hive สำหรับ Caching ผลลัพธ์ AI
class FallacyLocalDataSourceImpl implements FallacyLocalDataSource {
  final AppDatabase _database;
  final Box<dynamic> _cacheBox;

  /// Cache expiry duration ในวัน
  static const int _cacheExpiryDays = 7;

  FallacyLocalDataSourceImpl({
    required AppDatabase database,
    required Box<dynamic> cacheBox,
  })  : _database = database,
        _cacheBox = cacheBox;

  // ==================== Drift (SQLite) สำหรับ History ====================

  @override
  Future<List<FallacyRecordModel>> getHistory() async {
    try {
      final query = _database.select(_database.fallacyRecords)
        ..orderBy([
          (t) => OrderingTerm(
                expression: t.createdAt,
                mode: OrderingMode.desc,
              ),
        ]);

      final rows = await query.get();

      return rows.map((row) {
        return FallacyRecordModel(
          id: row.id,
          originalText: row.originalText,
          hasFallacy: row.hasFallacy,
          fallacyType: row.fallacyType,
          explanation: row.explanation,
          severity: row.severity,
          confidence: row.confidence,
          createdAt: row.createdAt,
        );
      }).toList();
    } catch (e) {
      throw DatabaseException('ไม่สามารถดึงประวัติการวิเคราะห์ได้: $e');
    }
  }

  @override
  Future<FallacyRecordModel> getAnalysisById(String id) async {
    try {
      final query = _database.select(_database.fallacyRecords)
        ..where((t) => t.id.equals(id));

      final row = await query.getSingleOrNull();

      if (row == null) {
        throw const NotFoundException('ไม่พบผลการวิเคราะห์');
      }

      return FallacyRecordModel(
        id: row.id,
        originalText: row.originalText,
        hasFallacy: row.hasFallacy,
        fallacyType: row.fallacyType,
        explanation: row.explanation,
        severity: row.severity,
        confidence: row.confidence,
        createdAt: row.createdAt,
      );
    } catch (e) {
      if (e is NotFoundException) rethrow;
      throw DatabaseException('ไม่สามารถดึงผลการวิเคราะห์ได้: $e');
    }
  }

  @override
  Future<void> saveAnalysis(FallacyRecordModel record) async {
    try {
      await _database.into(_database.fallacyRecords).insertOnConflictUpdate(
            FallacyRecordsCompanion(
              id: Value(record.id),
              originalText: Value(record.originalText),
              hasFallacy: Value(record.hasFallacy),
              fallacyType: Value(record.fallacyType),
              explanation: Value(record.explanation),
              severity: Value(record.severity),
              confidence: Value(record.confidence),
              createdAt: Value(record.createdAt),
            ),
          );
      print('บันทึกลง Drift database สำเร็จ');
    } catch (e) {
      throw DatabaseException('ไม่สามารถบันทึกผลการวิเคราะห์ได้: $e');
    }
  }

  @override
  Future<void> deleteAnalysis(String id) async {
    try {
      final deleted = await (_database.delete(_database.fallacyRecords)
            ..where((t) => t.id.equals(id)))
          .go();

      if (deleted == 0) {
        throw const NotFoundException('ไม่พบผลการวิเคราะห์ที่ต้องการลบ');
      }

      print('ลบจาก Drift database สำเร็จ');
    } catch (e) {
      if (e is NotFoundException) rethrow;
      throw DatabaseException('ไม่สามารถลบผลการวิเคราะห์ได้: $e');
    }
  }

  // ==================== Hive สำหรับ Caching ====================

  @override
  Future<CachedFallacyModel?> getCachedAnalysis(String textHash) async {
    try {
      final cachedData = _cacheBox.get(textHash);

      if (cachedData == null) {
        return null;
      }

      final model = CachedFallacyModel.fromJson(
        Map<String, dynamic>.from(cachedData as Map),
      );

      // ตรวจสอบว่าแคชหมดอายุหรือยัง
      final expiryDate = model.cachedAt.add(
        const Duration(days: _cacheExpiryDays),
      );

      if (DateTime.now().isAfter(expiryDate)) {
        await _cacheBox.delete(textHash);
        return null;
      }

      return model;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> cacheAnalysis(String textHash, CachedFallacyModel model) async {
    try {
      await _cacheBox.put(textHash, model.toJson());
    } catch (e) {
      throw CacheException('ไม่สามารถบันทึกแคชได้: $e');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      await _cacheBox.clear();
    } catch (e) {
      throw CacheException('ไม่สามารถล้างแคชได้: $e');
    }
  }
}