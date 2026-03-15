// ไฟล์: analyze_fallacy_usecase.dart
// คำอธิบาย: UseCase สำหรับวิเคราะห์ Logical Fallacy
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/fallacy_entity.dart';
import '../repositories/fallacy_repository.dart';

/// Parameters สำหรับ AnalyzeFallacyUseCase
class AnalyzeFallacyParams extends Equatable {
  /// ข้อความที่ต้องการวิเคราะห์
  final String text;

  const AnalyzeFallacyParams({required this.text});

  @override
  List<Object?> get props => [text];
}

/// UseCase สำหรับวิเคราะห์ข้อความเพื่อหา Logical Fallacy
class AnalyzeFallacyUseCase implements UseCase<FallacyEntity, AnalyzeFallacyParams> {
  final FallacyRepository _repository;

  /// Constructor รับ Repository
  AnalyzeFallacyUseCase(this._repository);

  @override
  Future<Either<Failure, FallacyEntity>> call(AnalyzeFallacyParams params) async {
    // Validate ความยาวข้อความ
    if (params.text.trim().isEmpty) {
      return const Left(ValidationFailure('กรุณากรอกข้อความที่ต้องการวิเคราะห์'));
    }

    if (params.text.trim().length < 15) {
      return const Left(ValidationFailure('ข้อความต้องมีความยาวอย่างน้อย 15 ตัวอักษร'));
    }

    if (params.text.trim().length > 10000) {
      return const Left(ValidationFailure('ข้อความต้องไม่เกิน 10,000 ตัวอักษร'));
    }

    // เรียกวิเคราะห์จาก repository
    return await _repository.analyzeText(params.text.trim());
  }
}

/// UseCase สำหรับดึงประวัติการวิเคราะห์
class GetHistoryUseCase implements UseCase<List<FallacyEntity>, NoParams> {
  final FallacyRepository _repository;

  GetHistoryUseCase(this._repository);

  @override
  Future<Either<Failure, List<FallacyEntity>>> call(NoParams params) async {
    return await _repository.getHistory();
  }
}

/// Parameters สำหรับ GetAnalysisByIdUseCase
class GetAnalysisByIdParams extends Equatable {
  final String id;

  const GetAnalysisByIdParams({required this.id});

  @override
  List<Object?> get props => [id];
}

/// UseCase สำหรับดึงผลการวิเคราะห์ตาม ID
class GetAnalysisByIdUseCase implements UseCase<FallacyEntity, GetAnalysisByIdParams> {
  final FallacyRepository _repository;

  GetAnalysisByIdUseCase(this._repository);

  @override
  Future<Either<Failure, FallacyEntity>> call(GetAnalysisByIdParams params) async {
    if (params.id.isEmpty) {
      return const Left(ValidationFailure('ID ไม่ถูกต้อง'));
    }
    return await _repository.getAnalysisById(params.id);
  }
}

/// Parameters สำหรับ DeleteAnalysisUseCase
class DeleteAnalysisParams extends Equatable {
  final String id;

  const DeleteAnalysisParams({required this.id});

  @override
  List<Object?> get props => [id];
}

/// UseCase สำหรับลบผลการวิเคราะห์
class DeleteAnalysisUseCase implements UseCase<void, DeleteAnalysisParams> {
  final FallacyRepository _repository;

  DeleteAnalysisUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call(DeleteAnalysisParams params) async {
    if (params.id.isEmpty) {
      return const Left(ValidationFailure('ID ไม่ถูกต้อง'));
    }
    return await _repository.deleteAnalysis(params.id);
  }
}

/// UseCase สำหรับล้างแคช
class ClearCacheUseCase implements UseCase<void, NoParams> {
  final FallacyRepository _repository;

  ClearCacheUseCase(this._repository);

  @override
  Future<Either<Failure, void>> call(NoParams params) async {
    return await _repository.clearCache();
  }
}