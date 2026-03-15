// ไฟล์: analyze_sentiment_usecase.dart
// คำอธิบาย: Use Case สำหรับวิเคราะห์อารมณ์ข้อความ
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../../core/usecases/usecase.dart';
import '../entities/sentiment_entity.dart';
import '../repositories/sentiment_repository.dart';

/// Use Case สำหรับวิเคราะห์อารมณ์ข้อความ
class AnalyzeSentimentUseCase implements UseCase<SentimentEntity, AnalyzeSentimentParams> {
  final SentimentRepository _repository;

  AnalyzeSentimentUseCase(this._repository);

  @override
  Future<Either<Failure, SentimentEntity>> call(AnalyzeSentimentParams params) {
    print('เริ่มวิเคราะห์อารมณ์ข้อความ...');
    return _repository.analyzeSentiment(params.text);
  }
}

/// Parameters สำหรับ AnalyzeSentimentUseCase
class AnalyzeSentimentParams {
  /// ข้อความที่ต้องการวิเคราะห์
  final String text;

  const AnalyzeSentimentParams({required this.text});
}