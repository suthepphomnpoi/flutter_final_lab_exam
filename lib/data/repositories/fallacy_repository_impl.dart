// ไฟล์: fallacy_repository_impl.dart
// คำอธิบาย: Implementation ของ FallacyRepository
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:crypto/crypto.dart';
import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/fallacy_entity.dart';
import '../../domain/repositories/fallacy_repository.dart';
import '../datasources/local/fallacy_local_data_source.dart';
import '../datasources/remote/fallacy_remote_data_source.dart';

/// Implementation ของ FallacyRepository
class FallacyRepositoryImpl implements FallacyRepository {
  final FallacyRemoteDataSource _remoteDataSource;
  final FallacyLocalDataSource _localDataSource;
  final Uuid _uuid;

  FallacyRepositoryImpl({
    required FallacyRemoteDataSource remoteDataSource,
    required FallacyLocalDataSource localDataSource,
    Uuid? uuid,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _uuid = uuid ?? const Uuid();

  /// สร้าง MD5 hash จากข้อความ
  String _generateTextHash(String text) {
    final bytes = utf8.encode(text.trim());
    final digest = md5.convert(bytes);
    return digest.toString();
  }

  /// แปลง Exception เป็น Failure
  Failure _mapExceptionToFailure(Exception e) {
    if (e is ServerException) {
      return ServerFailure(e.message);
    }
    if (e is NetworkException) {
      return NetworkFailure(e.message);
    }
    if (e is CacheException) {
      return CacheFailure(e.message);
    }
    if (e is DatabaseException) {
      return DatabaseFailure(e.message);
    }
    if (e is ParsingException) {
      return ParsingFailure(e.message);
    }
    if (e is NotFoundException) {
      return ValidationFailure(e.message);
    }
    return UnknownFailure(e.toString());
  }

  @override
  Future<Either<Failure, FallacyEntity>> analyzeText(String text) async {
    try {
      // 1. ตรวจสอบแคชก่อน
      final textHash = _generateTextHash(text);
      print('ตรวจสอบแคชสำหรับ hash: $textHash');

      final cachedResult = await _localDataSource.getCachedAnalysis(textHash);
      if (cachedResult != null) {
        print('พบข้อมูลในแคช ส่งผลลัพธ์กลับทันที');
        return Right(_cachedModelToEntity(cachedResult));
      }

      // 2. เรียก API ถ้าไม่มีในแคช
      print('ไม่พบในแคช เรียก API...');
      final response = await _remoteDataSource.analyzeText(text);

      // 3. สร้าง Entity จาก response
      final entity = FallacyEntity(
        id: _uuid.v4(),
        originalText: text,
        hasFallacy: response.hasFallacy,
        fallacyType: FallacyTypeExtension.fromString(response.type),
        explanation: response.explanation,
        severity: FallacySeverityExtension.fromString(response.severity),
        analyzedAt: DateTime.now(),
        confidence: response.confidence,
      );

      // 4. บันทึกลงแคช
      final cachedModel = CachedFallacyModel(
        id: entity.id,
        originalText: entity.originalText,
        hasFallacy: entity.hasFallacy,
        fallacyType: entity.fallacyType.name,
        explanation: entity.explanation,
        severity: entity.severity.name,
        analyzedAt: entity.analyzedAt,
        confidence: entity.confidence,
        cachedAt: DateTime.now(),
      );
      await _localDataSource.cacheAnalysis(textHash, cachedModel);

      // 5. บันทึกลงฐานข้อมูล
      await _saveToDatabase(entity);

      print('วิเคราะห์และบันทึกสำเร็จ');
      return Right(entity);
    } on Exception catch (e) {
      print('เกิดข้อผิดพลาดในการวิเคราะห์: $e');
      return Left(_mapExceptionToFailure(e));
    }
  }

  /// แปลง CachedFallacyModel เป็น FallacyEntity
  FallacyEntity _cachedModelToEntity(CachedFallacyModel model) {
    return FallacyEntity(
      id: model.id,
      originalText: model.originalText,
      hasFallacy: model.hasFallacy,
      fallacyType: FallacyTypeExtension.fromString(model.fallacyType),
      explanation: model.explanation,
      severity: FallacySeverityExtension.fromString(model.severity),
      analyzedAt: model.analyzedAt,
      confidence: model.confidence,
    );
  }

  /// บันทึกลงฐานข้อมูล Drift
  Future<void> _saveToDatabase(FallacyEntity entity) async {
    final record = FallacyRecordModel(
      id: entity.id,
      originalText: entity.originalText,
      hasFallacy: entity.hasFallacy,
      fallacyType: entity.fallacyType.name,
      explanation: entity.explanation,
      severity: entity.severity.name,
      confidence: entity.confidence,
      createdAt: entity.analyzedAt,
    );
    await _localDataSource.saveAnalysis(record);
  }

  @override
  Future<Either<Failure, List<FallacyEntity>>> getHistory() async {
    try {
      final records = await _localDataSource.getHistory();
      final entities = records.map(_recordToEntity).toList();
      print('ดึงประวัติสำเร็จ: ${entities.length} รายการ');
      return Right(entities);
    } on Exception catch (e) {
      print('เกิดข้อผิดพลาดในการดึงประวัติ: $e');
      return Left(_mapExceptionToFailure(e));
    }
  }

  /// แปลง FallacyRecordModel เป็น FallacyEntity
  FallacyEntity _recordToEntity(FallacyRecordModel record) {
    return FallacyEntity(
      id: record.id,
      originalText: record.originalText,
      hasFallacy: record.hasFallacy,
      fallacyType: FallacyTypeExtension.fromString(record.fallacyType),
      explanation: record.explanation,
      severity: FallacySeverityExtension.fromString(record.severity),
      analyzedAt: record.createdAt,
      confidence: record.confidence,
    );
  }

  @override
  Future<Either<Failure, FallacyEntity>> getAnalysisById(String id) async {
    try {
      final record = await _localDataSource.getAnalysisById(id);
      return Right(_recordToEntity(record));
    } on Exception catch (e) {
      print('เกิดข้อผิดพลาดในการดึงผลการวิเคราะห์: $e');
      return Left(_mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, void>> saveAnalysis(FallacyEntity fallacy) async {
    try {
      await _saveToDatabase(fallacy);
      print('บันทึกผลการวิเคราะห์สำเร็จ');
      return const Right(null);
    } on Exception catch (e) {
      print('เกิดข้อผิดพลาดในการบันทึก: $e');
      return Left(_mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAnalysis(String id) async {
    try {
      await _localDataSource.deleteAnalysis(id);
      print('ลบผลการวิเคราะห์สำเร็จ');
      return const Right(null);
    } on Exception catch (e) {
      print('เกิดข้อผิดพลาดในการลบ: $e');
      return Left(_mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, FallacyEntity?>> getCachedAnalysis(String textHash) async {
    try {
      final cached = await _localDataSource.getCachedAnalysis(textHash);
      if (cached == null) {
        return const Right(null);
      }
      return Right(_cachedModelToEntity(cached));
    } on Exception catch (e) {
      print('เกิดข้อผิดพลาดในการดึงแคช: $e');
      return Left(_mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, void>> cacheAnalysis(
    String textHash,
    FallacyEntity fallacy,
  ) async {
    try {
      final model = CachedFallacyModel(
        id: fallacy.id,
        originalText: fallacy.originalText,
        hasFallacy: fallacy.hasFallacy,
        fallacyType: fallacy.fallacyType.name,
        explanation: fallacy.explanation,
        severity: fallacy.severity.name,
        analyzedAt: fallacy.analyzedAt,
        confidence: fallacy.confidence,
        cachedAt: DateTime.now(),
      );
      await _localDataSource.cacheAnalysis(textHash, model);
      print('บันทึกแคชสำเร็จ');
      return const Right(null);
    } on Exception catch (e) {
      print('เกิดข้อผิดพลาดในการบันทึกแคช: $e');
      return Left(_mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, void>> clearCache() async {
    try {
      await _localDataSource.clearCache();
      print('ล้างแคชสำเร็จ');
      return const Right(null);
    } on Exception catch (e) {
      print('เกิดข้อผิดพลาดในการล้างแคช: $e');
      return Left(_mapExceptionToFailure(e));
    }
  }
}