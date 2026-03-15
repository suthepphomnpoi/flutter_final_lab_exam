// ไฟล์: sentiment_remote_data_source.dart
// คำอธิบาย: Remote Data Source สำหรับเรียก Gemini API วิเคราะห์อารมณ์
// ผู้เขียน: Logical Fallacy Detector Team

import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';
import '../../../domain/entities/sentiment_entity.dart';

/// Model สำหรับรับ response จาก Gemini API สำหรับ Sentiment
class SentimentResponseModel {
  final String sentimentType;
  final double score;
  final String explanation;
  final double confidence;
  final List<String> emotions;

  SentimentResponseModel({
    required this.sentimentType,
    required this.score,
    required this.explanation,
    required this.confidence,
    this.emotions = const [],
  });

  factory SentimentResponseModel.fromJson(Map<String, dynamic> json) {
    return SentimentResponseModel(
      sentimentType: json['sentiment'] as String? ?? 'neutral',
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      explanation: json['explanation'] as String? ?? '',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 1.0,
      emotions: (json['emotions'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
    );
  }
}

/// Remote Data Source สำหรับวิเคราะห์อารมณ์
abstract class SentimentRemoteDataSource {
  /// วิเคราะห์อารมณ์ข้อความผ่าน Gemini API
  Future<SentimentResponseModel> analyzeSentiment(String text);
}

/// Implementation ของ SentimentRemoteDataSource
class SentimentRemoteDataSourceImpl implements SentimentRemoteDataSource {
  final Dio _dio;

  SentimentRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  /// Prompt สำหรับให้ Gemini วิเคราะห์ Sentiment
  static const String _sentimentPrompt = '''
คุณเป็นผู้เชี่ยวชาญด้านการวิเคราะห์อารมณ์และความรู้สึกในข้อความ จงวิเคราะห์ข้อความต่อไปนี้

ข้อความที่ต้องการวิเคราะห์:
"""
{text}
"""

กรุณาตอบกลับมาเป็น JSON format เท่านั้น โดยไม่ต้องมี markdown code block หรือตัวห่อหุ้มใดๆ:

{
  "sentiment": "ประเภทอารมณ์หลัก" ("positive", "negative", "neutral", หรือ "mixed"),
  "score": number (-1.0 ถึง 1.0, โดย -1.0 = ลบมาก, 0 = กลาง, 1.0 = บวกมาก),
  "explanation": "คำอธิบายว่าทำไมข้อความนี้ถูกจัดเป็นอารมณ์ประเภทนี้ (เป็นภาษาไทย)",
  "confidence": number (0.0 - 1.0 ความมั่นใจในการวิเคราะห์),
  "emotions": ["อารมณ์ย่อยที่พบ"] (เช่น "โกรธ", "เศร้า", "กลัว", "สุข", "ตื่นเต้น", "ผิดหวัง", "พอใจ")
}

หมายเหตุ:
- พิจารณาทั้งคำศัพท์ โทนเสียง และบริบทโดยรวมของข้อความ
- หากข้อความมีทั้งอารมณ์บวกและลบในปริมาณใกล้เคียงกัน ให้จัดเป็น "mixed"
''';

  @override
  Future<SentimentResponseModel> analyzeSentiment(String text) async {
    try {
      print('เริ่มเรียก Gemini API เพื่อวิเคราะห์อารมณ์...');

      final requestBody = {
        'contents': [
          {
            'parts': [
              {
                'text': _sentimentPrompt.replaceAll('{text}', text),
              }
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.2,
          'topK': 40,
          'topP': 0.95,
          'maxOutputTokens': 2048,
        },
        'safetySettings': [
          {
            'category': 'HARM_CATEGORY_HARASSMENT',
            'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
          },
          {
            'category': 'HARM_CATEGORY_HATE_SPEECH',
            'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
          },
          {
            'category': 'HARM_CATEGORY_SEXUALLY_EXPLICIT',
            'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
          },
          {
            'category': 'HARM_CATEGORY_DANGEROUS_CONTENT',
            'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
          },
        ],
      };

      final response = await _dio.post(
        AppConstants.geminiBaseUrl,
        data: requestBody,
      );

      if (response.statusCode != 200) {
        throw ServerException('API ตอบกลับด้วย status code: ${response.statusCode}');
      }

      final responseData = response.data as Map<String, dynamic>;
      final candidates = responseData['candidates'] as List?;

      if (candidates == null || candidates.isEmpty) {
        throw const ServerException('ไม่ได้รับผลการวิเคราะห์จาก API');
      }

      // ตรวจสอบ finishReason
      final finishReason = candidates[0]['finishReason'] as String?;
      if (finishReason == 'MAX_TOKENS') {
        print('คำเตือน: API ตัด response กลางคัน (MAX_TOKENS)');
        // ลองอีกครั้งด้วยคำขอสั้นลง
        return _analyzeWithFallback(text);
      }

      final content = candidates[0]['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List?;

      if (parts == null || parts.isEmpty) {
        throw const ServerException('ไม่พบเนื้อหาในผลการวิเคราะห์');
      }

      String responseText = parts[0]['text'] as String? ?? '';
      print('ผลการวิเคราะห์อารมณ์จาก API: $responseText');

      responseText = _cleanJsonResponse(responseText);

      // ตรวจสอบว่า JSON สมบูรณ์หรือไม่
      if (!_isValidJson(responseText)) {
        print('คำเตือน: JSON ไม่สมบูรณ์ ใช้ fallback');
        return _analyzeWithFallback(text);
      }

      final jsonMap = jsonDecode(responseText) as Map<String, dynamic>;

      print('วิเคราะห์อารมณ์สำเร็จ');
      return SentimentResponseModel.fromJson(jsonMap);
    } on DioException catch (e) {
      print('เกิดข้อผิดพลาดจาก Dio: ${e.message}');
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw const TimeoutException();
      }
      if (e.type == DioExceptionType.connectionError) {
        throw const NetworkException('ไม่สามารถเชื่อมต่ออินเทอร์เน็ตได้');
      }
      throw ServerException(e.message ?? 'เกิดข้อผิดพลาดจากเซิร์ฟเวอร์');
    } on FormatException catch (e) {
      print('เกิดข้อผิดพลาดในการแปลง JSON: $e');
      throw const ParsingException('ไม่สามารถแปลงผลการวิเคราะห์ได้');
    } catch (e) {
      print('เกิดข้อผิดพลาดที่ไม่คาดคิด: $e');
      if (e is AppException) rethrow;
      throw ServerException('เกิดข้อผิดพลาด: $e');
    }
  }

  String _cleanJsonResponse(String response) {
    String cleaned = response.trim();
    if (cleaned.startsWith('```json')) {
      cleaned = cleaned.substring(7);
    } else if (cleaned.startsWith('```')) {
      cleaned = cleaned.substring(3);
    }
    if (cleaned.endsWith('```')) {
      cleaned = cleaned.substring(0, cleaned.length - 3);
    }
    return cleaned.trim();
  }

  /// ตรวจสอบว่า JSON สมบูรณ์หรือไม่
  bool _isValidJson(String jsonString) {
    try {
      jsonDecode(jsonString);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Fallback เมื่อ API ตอบไม่สมบูรณ์ - ใช้การวิเคราะห์แบบง่าย
  Future<SentimentResponseModel> _analyzeWithFallback(String text) async {
    print('ใช้ fallback สำหรับการวิเคราะห์อารมณ์');
    
    // วิเคราะห์แบบง่ายโดยใช้ keyword matching
    final positiveWords = ['สุข', 'ดี', 'รัก', 'ชอบ', 'พอใจ', 'เยี่ยม', 'ยอดเยี่ยม', 'happy', 'good', 'love'];
    final negativeWords = ['เศร้า', 'เสียใจ', 'โกรธ', 'เกลียด', 'ผิดหวัง', 'แย่', 'sad', 'angry', 'hate', 'bad'];
    
    int positiveCount = 0;
    int negativeCount = 0;
    
    for (final word in positiveWords) {
      if (text.toLowerCase().contains(word)) positiveCount++;
    }
    for (final word in negativeWords) {
      if (text.toLowerCase().contains(word)) negativeCount++;
    }
    
    String sentimentType;
    double score;
    
    if (positiveCount > negativeCount) {
      sentimentType = 'positive';
      score = 0.5;
    } else if (negativeCount > positiveCount) {
      sentimentType = 'negative';
      score = -0.5;
    } else {
      sentimentType = 'neutral';
      score = 0.0;
    }
    
    return SentimentResponseModel(
      sentimentType: sentimentType,
      score: score,
      explanation: 'วิเคราะห์แบบง่าย (API ตอบไม่ครบ)',
      confidence: 0.5,
      emotions: [],
    );
  }
}
