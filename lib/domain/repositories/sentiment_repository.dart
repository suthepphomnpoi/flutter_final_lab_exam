// ไฟล์: sentiment_repository.dart
// คำอธิบาย: Repository Interface สำหรับ Sentiment Analysis
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:dartz/dartz.dart';

import '../../core/errors/failures.dart';
import '../entities/sentiment_entity.dart';

/// Repository Interface สำหรับ Sentiment Analysis
abstract class SentimentRepository {
  /// วิเคราะห์อารมณ์ของข้อความ
  /// 
  /// ส่งคืน [SentimentEntity] หากสำเร็จ
  /// ส่งคืน [Failure] หากล้มเหลว
  Future<Either<Failure, SentimentEntity>> analyzeSentiment(String text);
}