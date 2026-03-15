// ไฟล์: fallacy_repository.dart
// คำอธิบาย: Interface สำหรับ Fallacy Repository ใน Domain Layer
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/fallacy_entity.dart';

/// Repository Interface สำหรับจัดการ Fallacy
abstract class FallacyRepository {
  /// วิเคราะห์ข้อความเพื่อหา Logical Fallacy
  /// 
  /// Parameters:
  /// - [text] ข้อความที่ต้องการวิเคราะห์
  /// 
  /// Returns:
  /// - [Either<Failure, FallacyEntity>] ผลการวิเคราะห์หรือข้อผิดพลาด
  Future<Either<Failure, FallacyEntity>> analyzeText(String text);

  /// ดึงประวัติการวิเคราะห์ทั้งหมด
  /// 
  /// Returns:
  /// - [Either<Failure, List<FallacyEntity>>] รายการประวัติหรือข้อผิดพลาด
  Future<Either<Failure, List<FallacyEntity>>> getHistory();

  /// ดึงผลการวิเคราะห์ตาม ID
  /// 
  /// Parameters:
  /// - [id] ID ของการวิเคราะห์
  /// 
  /// Returns:
  /// - [Either<Failure, FallacyEntity>] ผลการวิเคราะห์หรือข้อผิดพลาด
  Future<Either<Failure, FallacyEntity>> getAnalysisById(String id);

  /// บันทึกผลการวิเคราะห์ลงฐานข้อมูล
  /// 
  /// Parameters:
  /// - [fallacy] ผลการวิเคราะห์ที่ต้องการบันทึก
  /// 
  /// Returns:
  /// - [Either<Failure, void>] สำเร็จหรือข้อผิดพลาด
  Future<Either<Failure, void>> saveAnalysis(FallacyEntity fallacy);

  /// ลบผลการวิเคราะห์ตาม ID
  /// 
  /// Parameters:
  /// - [id] ID ของการวิเคราะห์ที่ต้องการลบ
  /// 
  /// Returns:
  /// - [Either<Failure, void>] สำเร็จหรือข้อผิดพลาด
  Future<Either<Failure, void>> deleteAnalysis(String id);

  /// ตรวจสอบว่ามีข้อมูลในแคชหรือไม่
  /// 
  /// Parameters:
  /// - [textHash] Hash ของข้อความ (MD5)
  /// 
  /// Returns:
  /// - [Either<Failure, FallacyEntity?>] ผลการวิเคราะห์จากแคชหรือ null
  Future<Either<Failure, FallacyEntity?>> getCachedAnalysis(String textHash);

  /// บันทึกผลการวิเคราะห์ลงแคช
  /// 
  /// Parameters:
  /// - [textHash] Hash ของข้อความ (MD5)
  /// - [fallacy] ผลการวิเคราะห์ที่ต้องการบันทึก
  /// 
  /// Returns:
  /// - [Either<Failure, void>] สำเร็จหรือข้อผิดพลาด
  Future<Either<Failure, void>> cacheAnalysis(
    String textHash,
    FallacyEntity fallacy,
  );

  /// ล้างแคชทั้งหมด
  /// 
  /// Returns:
  /// - [Either<Failure, void>] สำเร็จหรือข้อผิดพลาด
  Future<Either<Failure, void>> clearCache();
}