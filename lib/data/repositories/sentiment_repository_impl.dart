// ไฟล์: sentiment_repository_impl.dart
// คำอธิบาย: Implementation ของ SentimentRepository
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/sentiment_entity.dart';
import '../../domain/repositories/sentiment_repository.dart';
import '../datasources/remote/sentiment_remote_data_source.dart';

/// Implementation ของ SentimentRepository
class SentimentRepositoryImpl implements SentimentRepository {
  final SentimentRemoteDataSource _remoteDataSource;
  final Uuid _uuid;

  SentimentRepositoryImpl({
    required SentimentRemoteDataSource remoteDataSource,
    Uuid? uuid,
  })  : _remoteDataSource = remoteDataSource,
        _uuid = uuid ?? const Uuid();

  @override
  Future<Either<Failure, SentimentEntity>> analyzeSentiment(String text) async {
    try {
      print('เรียก Remote Data Source เพื่อวิเคราะห์อารมณ์...');
      final response = await _remoteDataSource.analyzeSentiment(text);

      // แปลง response เป็น Entity
      final entity = SentimentEntity(
        id: _uuid.v4(),
        originalText: text,
        sentimentType: SentimentTypeExtension.fromString(response.sentimentType),
        score: response.score.clamp(-1.0, 1.0),
        confidence: response.confidence.clamp(0.0, 1.0),
        emotions: response.emotions,
        explanation: response.explanation,
        analyzedAt: DateTime.now(),
      );

      print('วิเคราะห์อารมณ์สำเร็จ: ${entity.sentimentType.thaiName}');
      return Right(entity);
    } on ServerException catch (e) {
      print('เกิด ServerException: ${e.message}');
      return Left(ServerFailure(e.message));
    } on TimeoutException catch (e) {
      print('เกิด TimeoutException: ${e.message}');
      return Left(ServerFailure('การเชื่อมต่อหมดเวลา: ${e.message}'));
    } on NetworkException catch (e) {
      print('เกิด NetworkException: ${e.message}');
      return Left(NetworkFailure(e.message));
    } on ParsingException catch (e) {
      print('เกิด ParsingException: ${e.message}');
      return Left(const ParsingFailure('ไม่สามารถแปลงข้อมูลได้'));
    } catch (e) {
      print('เกิดข้อผิดพลาดที่ไม่คาดคิด: $e');
      return Left(ServerFailure('เกิดข้อผิดพลาด: $e'));
    }
  }
}