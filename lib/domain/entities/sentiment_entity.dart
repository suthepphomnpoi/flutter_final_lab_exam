// ไฟล์: sentiment_entity.dart
// คำอธิบาย: Entity สำหรับผลการวิเคราะห์อารมณ์ (Sentiment Analysis)
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:equatable/equatable.dart';

/// Enum สำหรับประเภทของอารมณ์
enum SentimentType {
  /// บวก - มีความสุข พอใจ ดีใจ
  positive,

  /// ลบ - โกรธ เศร้า ผิดหวัง
  negative,

  /// กลาง - เป็นกลาง ไม่ชัดเจน
  neutral,

  /// ผสม - มีทั้งบวกและลบ
  mixed,
}

/// Extension สำหรับแปลง SentimentType
extension SentimentTypeExtension on SentimentType {
  /// แปลงเป็นข้อความภาษาไทย
  String get thaiName {
    switch (this) {
      case SentimentType.positive:
        return 'เชิงบวก';
      case SentimentType.negative:
        return 'เชิงลบ';
      case SentimentType.neutral:
        return 'เป็นกลาง';
      case SentimentType.mixed:
        return 'ผสม';
    }
  }

  /// แปลงเป็นข้อความอธิบาย
  String get description {
    switch (this) {
      case SentimentType.positive:
        return 'ข้อความมีอารมณ์เชิงบวก เช่น ความสุข ความพอใจ ความดีใจ';
      case SentimentType.negative:
        return 'ข้อความมีอารมณ์เชิงลบ เช่น ความโกรธ ความเศร้า ความผิดหวัง';
      case SentimentType.neutral:
        return 'ข้อความมีอารมณ์เป็นกลาง ไม่เอนเอียงไปทางใด';
      case SentimentType.mixed:
        return 'ข้อความมีอารมณ์ผสม ทั้งเชิงบวกและเชิงลบ';
    }
  }

  /// แปลงจาก string เป็น enum
  static SentimentType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'positive':
      case 'บวก':
      case 'เชิงบวก':
        return SentimentType.positive;
      case 'negative':
      case 'ลบ':
      case 'เชิงลบ':
        return SentimentType.negative;
      case 'neutral':
      case 'กลาง':
      case 'เป็นกลาง':
        return SentimentType.neutral;
      case 'mixed':
      case 'ผสม':
        return SentimentType.mixed;
      default:
        return SentimentType.neutral;
    }
  }
}

/// Entity สำหรับผลการวิเคราะห์อารมณ์
class SentimentEntity extends Equatable {
  /// ID ของการวิเคราะห์
  final String id;

  /// ข้อความต้นฉบับ
  final String originalText;

  /// ประเภทของอารมณ์หลัก
  final SentimentType sentimentType;

  /// คะแนนอารมณ์ (-1.0 ถึง 1.0)
  /// -1.0 = ลบมาก, 0 = กลาง, 1.0 = บวกมาก
  final double score;

  /// ความมั่นใจในการวิเคราะห์ (0.0 - 1.0)
  final double confidence;

  /// อารมณ์ย่อยที่พบ (เช่น โกรธ, เศร้า, กลัว, สุข)
  final List<String> emotions;

  /// คำอธิบายผลการวิเคราะห์
  final String explanation;

  /// วันเวลาที่วิเคราะห์
  final DateTime analyzedAt;

  const SentimentEntity({
    required this.id,
    required this.originalText,
    required this.sentimentType,
    required this.score,
    required this.confidence,
    this.emotions = const [],
    required this.explanation,
    required this.analyzedAt,
  });

  @override
  List<Object?> get props => [
        id,
        originalText,
        sentimentType,
        score,
        confidence,
        emotions,
        explanation,
        analyzedAt,
      ];

  /// สร้าง copy พร้อมแก้ไขบาง field
  SentimentEntity copyWith({
    String? id,
    String? originalText,
    SentimentType? sentimentType,
    double? score,
    double? confidence,
    List<String>? emotions,
    String? explanation,
    DateTime? analyzedAt,
  }) {
    return SentimentEntity(
      id: id ?? this.id,
      originalText: originalText ?? this.originalText,
      sentimentType: sentimentType ?? this.sentimentType,
      score: score ?? this.score,
      confidence: confidence ?? this.confidence,
      emotions: emotions ?? this.emotions,
      explanation: explanation ?? this.explanation,
      analyzedAt: analyzedAt ?? this.analyzedAt,
    );
  }
}