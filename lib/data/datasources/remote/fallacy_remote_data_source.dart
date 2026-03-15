// ไฟล์: fallacy_remote_data_source.dart
// คำอธิบาย: Remote Data Source สำหรับเรียก Gemini API
// ผู้เขียน: Logical Fallacy Detector Team

import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/errors/exceptions.dart';

/// Model สำหรับรับ response จาก Gemini API
class GeminiResponseModel {
  final bool hasFallacy;
  final String type;
  final String explanation;
  final String severity;
  final double confidence;

  GeminiResponseModel({
    required this.hasFallacy,
    required this.type,
    required this.explanation,
    required this.severity,
    this.confidence = 1.0,
  });

  factory GeminiResponseModel.fromJson(Map<String, dynamic> json) {
    return GeminiResponseModel(
      hasFallacy: json['hasFallacy'] as bool? ?? false,
      type: json['type'] as String? ?? 'unknown',
      explanation: json['explanation'] as String? ?? '',
      severity: json['severity'] as String? ?? 'normal',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 1.0,
    );
  }
}

/// Remote Data Source สำหรับเรียก Gemini API
abstract class FallacyRemoteDataSource {
  /// วิเคราะห์ข้อความผ่าน Gemini API
  Future<GeminiResponseModel> analyzeText(String text);
}

/// Implementation ของ FallacyRemoteDataSource
class FallacyRemoteDataSourceImpl implements FallacyRemoteDataSource {
  final Dio _dio;

  FallacyRemoteDataSourceImpl({required Dio dio}) : _dio = dio;

  /// Prompt สำหรับให้ Gemini วิเคราะห์ Logical Fallacy
  static const String _analysisPrompt = '''
คุณเป็นผู้เชี่ยวชาญด้านตรรกะและการวิเคราะห์ข้อความ จงวิเคราะห์ข้อความต่อไปนี้ว่ามี Logical Fallacy (ตรรกะวิบัติ) หรือไม่

ข้อความที่ต้องการวิเคราะห์:
"""
{text}
"""

กรุณาตอบกลับมาเป็น JSON format เท่านั้น โดยไม่ต้องมี markdown code block หรือตัวห่อหุ้มใดๆ:

{
  "hasFallacy": boolean (true ถ้ามี fallacy, false ถ้าไม่มี),
  "type": "ประเภทของ fallacy" (เช่น "Ad Hominem", "Straw Man", "False Dilemma", "Slippery Slope", "Circular Reasoning", "Hasty Generalization", "Red Herring", "Appeal to Authority", "Appeal to Emotion", "Post Hoc", "Bandwagon", หรือ "None" ถ้าไม่มี fallacy),
  "explanation": "คำอธิบายว่าทำไมข้อความนี้จึงเป็นหรือไม่เป็น fallacy (เป็นภาษาไทย)",
  "severity": "ระดับความรุนแรง" ("normal", "mild", "moderate", หรือ "severe"),
  "confidence": number (0.0 - 1.0 ความมั่นใจในการวิเคราะห์)
}

หมายเหตุ: 
- หากข้อความไม่มี fallacy ให้ตั้งค่า hasFallacy เป็น false, type เป็น "None", และ severity เป็น "normal"
- พิจารณาทั้งบริบทและความหมายโดยรวมของข้อความ
''';

  @override
  Future<GeminiResponseModel> analyzeText(String text) async {
    try {
      print('เริ่มเรียก Gemini API เพื่อวิเคราะห์ข้อความ...');

      // เตรียม request body สำหรับ Gemini API
      final requestBody = {
        'contents': [
          {
            'parts': [
              {
                'text': _analysisPrompt.replaceAll('{text}', text),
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

      // แปลง response จาก Gemini
      final responseData = response.data as Map<String, dynamic>;
      final candidates = responseData['candidates'] as List?;

      if (candidates == null || candidates.isEmpty) {
        throw const ServerException('ไม่ได้รับผลการวิเคราะห์จาก API');
      }

      // ตรวจสอบ finishReason
      final finishReason = candidates[0]['finishReason'] as String?;
      if (finishReason == 'MAX_TOKENS') {
        print('คำเตือน: API ตัด response กลางคัน (MAX_TOKENS)');
        return _analyzeWithFallback(text);
      }

      // ดึงข้อความจาก response
      final content = candidates[0]['content'] as Map<String, dynamic>?;
      final parts = content?['parts'] as List?;

      if (parts == null || parts.isEmpty) {
        throw const ServerException('ไม่พบเนื้อหาในผลการวิเคราะห์');
      }

      String responseText = parts[0]['text'] as String? ?? '';
      print('ผลการวิเคราะห์จาก API: $responseText');

      // ทำความสะอาด response (ลบ markdown code block ถ้ามี)
      responseText = _cleanJsonResponse(responseText);

      // ตรวจสอบว่า JSON สมบูรณ์หรือไม่
      if (!_isValidJson(responseText)) {
        print('คำเตือน: JSON ไม่สมบูรณ์ ใช้ fallback');
        return _analyzeWithFallback(text);
      }

      // แปลง JSON string เป็น Map
      final jsonMap = jsonDecode(responseText) as Map<String, dynamic>;

      print('วิเคราะห์ข้อความสำเร็จ');
      return GeminiResponseModel.fromJson(jsonMap);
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

  /// ทำความสะอาด JSON response จาก markdown code blocks
  String _cleanJsonResponse(String response) {
    // ลบ ```json และ ``` ถ้ามี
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
  Future<GeminiResponseModel> _analyzeWithFallback(String text) async {
    print('ใช้ fallback สำหรับการวิเคราะห์ตรรกะวิบัติ');
    
    // วิเคราะห์แบบง่ายโดยใช้ keyword matching สำหรับ fallacy ทั่วไป
    final fallacyPatterns = {
      'Ad Hominem': ['คน', 'ตัวคน', 'ไอ้', 'มึง', 'กู', 'คนแบบนี้'],
      'False Dilemma': ['ต้อง', 'ไม่อย่างให้อย่าง', 'แค่สองทาง', 'ทางเลือกเดียว'],
      'Hasty Generalization': ['ทุกคน', 'ทั้งหมด', 'ไม่มีใคร', 'ไอ้พวกนี้'],
      'Appeal to Emotion': ['น่าสงสาร', 'ใจร้าย', 'โหดร้าย', 'น่ากลัว'],
      'Slippery Slope': ['แล้วจะ', 'จะทำให้', 'ตามมาด้วย', 'บานปลาย'],
    };
    
    for (final entry in fallacyPatterns.entries) {
      for (final pattern in entry.value) {
        if (text.contains(pattern)) {
          return GeminiResponseModel(
            hasFallacy: true,
            type: entry.key,
            explanation: 'วิเคราะห์แบบง่าย (API ตอบไม่ครบ) - พบรูปแบบที่คล้ายกับ ${entry.key}',
            severity: 'mild',
            confidence: 0.5,
          );
        }
      }
    }
    
    // ไม่พบ fallacy pattern
    return GeminiResponseModel(
      hasFallacy: false,
      type: 'None',
      explanation: 'วิเคราะห์แบบง่าย (API ตอบไม่ครบ) - ไม่พบรูปแบบตรรกะวิบัติที่ชัดเจน',
      severity: 'normal',
      confidence: 0.5,
    );
  }
}
