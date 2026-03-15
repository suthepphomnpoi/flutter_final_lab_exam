// ไฟล์: fallacy_entity.dart
// คำอธิบาย: Entity สำหรับ Logical Fallacy ใน Domain Layer
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:equatable/equatable.dart';

/// Enum สำหรับระดับความรุนแรงของ Fallacy
enum FallacySeverity {
  /// ปกติ - ไม่พบ Fallacy
  normal,

  /// เล็กน้อย - มีความเอนเอียงเล็กน้อย
  mild,

  /// ปานกลาง - มี Fallacy ชัดเจน
  moderate,

  /// รุนแรง - มี Fallacy รุนแรง
  severe,
}

/// Extension สำหรับแปลง FallacySeverity เป็นข้อความ
extension FallacySeverityExtension on FallacySeverity {
  /// แปลงเป็นข้อความภาษาไทย
  String get thaiName {
    switch (this) {
      case FallacySeverity.normal:
        return 'ปกติ';
      case FallacySeverity.mild:
        return 'เล็กน้อย';
      case FallacySeverity.moderate:
        return 'ปานกลาง';
      case FallacySeverity.severe:
        return 'รุนแรง';
    }
  }

  /// แปลงเป็นข้อความภาษาอังกฤษ
  String get englishName {
    switch (this) {
      case FallacySeverity.normal:
        return 'Normal';
      case FallacySeverity.mild:
        return 'Mild';
      case FallacySeverity.moderate:
        return 'Moderate';
      case FallacySeverity.severe:
        return 'Severe';
    }
  }

  /// แปลงจาก string เป็น enum
  static FallacySeverity fromString(String value) {
    switch (value.toLowerCase()) {
      case 'normal':
      case 'none':
      case 'ไม่มี':
        return FallacySeverity.normal;
      case 'mild':
      case 'low':
      case 'เล็กน้อย':
        return FallacySeverity.mild;
      case 'moderate':
      case 'medium':
      case 'ปานกลาง':
        return FallacySeverity.moderate;
      case 'severe':
      case 'high':
      case 'รุนแรง':
        return FallacySeverity.severe;
      default:
        return FallacySeverity.normal;
    }
  }
}

/// Enum สำหรับประเภทของ Logical Fallacy
enum FallacyType {
  /// Ad Hominem - โจมตีบุคคล
  adHominem,

  /// Straw Man - บิดเบือนคำพูด
  strawMan,

  /// False Dilemma - สร้างทางเลือกจำกัด
  falseDilemma,

  /// Slippery Slope - ทำนายผลแบบเลื่อนลื่น
  slipperySlope,

  /// Circular Reasoning - ให้เหตุผลแบบวนซ้ำ
  circularReasoning,

  /// Hasty Generalization - สรุปเร็วเกินไป
  hastyGeneralization,

  /// Red Herring - เบี่ยงเบนประเด็น
  redHerring,

  /// Appeal to Authority - อ้างอิงผู้มีอำนาจ
  appealToAuthority,

  /// Appeal to Emotion - อุทธรณ์ต่ออารมณ์
  appealToEmotion,

  /// Post Hoc - สาเหตุผิดๆ
  postHoc,

  /// Bandwagon - กระแสนิยม
  bandwagon,

  /// No Fallacy - ไม่พบ Fallacy
  noFallacy,

  /// Unknown - ไม่ระบุ
  unknown,
}

/// Extension สำหรับแปลง FallacyType
extension FallacyTypeExtension on FallacyType {
  /// แปลงเป็นข้อความภาษาไทย
  String get thaiName {
    switch (this) {
      case FallacyType.adHominem:
        return 'โจมตีบุคคล (Ad Hominem)';
      case FallacyType.strawMan:
        return 'บิดเบือนคำพูด (Straw Man)';
      case FallacyType.falseDilemma:
        return 'สร้างทางเลือกจำกัด (False Dilemma)';
      case FallacyType.slipperySlope:
        return 'ทำนายผลเลื่อนลื่น (Slippery Slope)';
      case FallacyType.circularReasoning:
        return 'ให้เหตุผลวนซ้ำ (Circular Reasoning)';
      case FallacyType.hastyGeneralization:
        return 'สรุปเร็วเกินไป (Hasty Generalization)';
      case FallacyType.redHerring:
        return 'เบี่ยงเบนประเด็น (Red Herring)';
      case FallacyType.appealToAuthority:
        return 'อ้างอิงผู้มีอำนาจ (Appeal to Authority)';
      case FallacyType.appealToEmotion:
        return 'อุทธรณ์ต่ออารมณ์ (Appeal to Emotion)';
      case FallacyType.postHoc:
        return 'สาเหตุผิดๆ (Post Hoc)';
      case FallacyType.bandwagon:
        return 'กระแสนิยม (Bandwagon)';
      case FallacyType.noFallacy:
        return 'ไม่พบ Fallacy';
      case FallacyType.unknown:
        return 'ไม่ระบุประเภท';
    }
  }

  /// แปลงเป็นข้อความอธิบายสั้นๆ
  String get shortDescription {
    switch (this) {
      case FallacyType.adHominem:
        return 'โจมตีตัวบุคคลแทนการโต้แย้งข้อความ';
      case FallacyType.strawMan:
        return 'บิดเบือนคำพูดของฝ่ายตรงข้ามเพื่อโจมตีง่ายขึ้น';
      case FallacyType.falseDilemma:
        return 'แสดงว่ามีเพียง 2 ทางเลือกทั้งที่มีมากกว่านั้น';
      case FallacyType.slipperySlope:
        return 'อ้างว่าการกระทำหนึ่งจะนำไปสู่ผลร้ายแบบลูกโซ่';
      case FallacyType.circularReasoning:
        return 'ใช้ข้อสรุปมาเป็นข้อตั้ง';
      case FallacyType.hastyGeneralization:
        return 'สรุปจากตัวอย่างที่ไม่เพียงพอ';
      case FallacyType.redHerring:
        return 'นำเสนอข้อมูลที่ไม่เกี่ยวข้องเพื่อเบี่ยงเบนความสนใจ';
      case FallacyType.appealToAuthority:
        return 'อ้างความคิดเห็นของผู้มีชื่อเสียงแทนข้อเท็จจริง';
      case FallacyType.appealToEmotion:
        return 'ใช้อารมณ์แทนเหตุผลในการโน้มน้าว';
      case FallacyType.postHoc:
        return 'สันนิษฐานว่าเหตุการณ์ที่ตามมาคือผลจากเหตุการณ์ก่อนหน้า';
      case FallacyType.bandwagon:
        return 'อ้างว่าสิ่งที่หลายคนเชื่อต้องเป็นจริง';
      case FallacyType.noFallacy:
        return 'ไม่พบตรรกะวิบัติในข้อความ';
      case FallacyType.unknown:
        return 'ไม่สามารถระบุประเภทได้';
    }
  }

  /// แปลงจาก string เป็น enum
  static FallacyType fromString(String value) {
    final lowerValue = value.toLowerCase();
    if (lowerValue.contains('ad hominem') || lowerValue.contains('โจมตี')) {
      return FallacyType.adHominem;
    }
    if (lowerValue.contains('straw man') || lowerValue.contains('บิดเบือน')) {
      return FallacyType.strawMan;
    }
    if (lowerValue.contains('false dilemma') ||
        lowerValue.contains('ทางเลือกจำกัด')) {
      return FallacyType.falseDilemma;
    }
    if (lowerValue.contains('slippery slope') || lowerValue.contains('เลื่อน')) {
      return FallacyType.slipperySlope;
    }
    if (lowerValue.contains('circular') || lowerValue.contains('วนซ้ำ')) {
      return FallacyType.circularReasoning;
    }
    if (lowerValue.contains('hasty') || lowerValue.contains('สรุปเร็ว')) {
      return FallacyType.hastyGeneralization;
    }
    if (lowerValue.contains('red herring') || lowerValue.contains('เบี่ยงเบน')) {
      return FallacyType.redHerring;
    }
    if (lowerValue.contains('authority') || lowerValue.contains('อำนาจ')) {
      return FallacyType.appealToAuthority;
    }
    if (lowerValue.contains('emotion') || lowerValue.contains('อารมณ์')) {
      return FallacyType.appealToEmotion;
    }
    if (lowerValue.contains('post hoc') || lowerValue.contains('สาเหตุ')) {
      return FallacyType.postHoc;
    }
    if (lowerValue.contains('bandwagon') || lowerValue.contains('กระแส')) {
      return FallacyType.bandwagon;
    }
    if (lowerValue.contains('no fallacy') ||
        lowerValue.contains('ไม่พบ') ||
        lowerValue.contains('none')) {
      return FallacyType.noFallacy;
    }
    return FallacyType.unknown;
  }
}

/// Entity สำหรับผลการวิเคราะห์ Fallacy
class FallacyEntity extends Equatable {
  /// ID ของการวิเคราะห์
  final String id;

  /// ข้อความต้นฉบับ
  final String originalText;

  /// มี Fallacy หรือไม่
  final bool hasFallacy;

  /// ประเภทของ Fallacy
  final FallacyType fallacyType;

  /// คำอธิบายผลการวิเคราะห์
  final String explanation;

  /// ระดับความรุนแรง
  final FallacySeverity severity;

  /// วันเวลาที่วิเคราะห์
  final DateTime analyzedAt;

  /// คะแนนความมั่นใจ (0.0 - 1.0)
  final double confidence;

  const FallacyEntity({
    required this.id,
    required this.originalText,
    required this.hasFallacy,
    required this.fallacyType,
    required this.explanation,
    required this.severity,
    required this.analyzedAt,
    this.confidence = 1.0,
  });

  @override
  List<Object?> get props => [
        id,
        originalText,
        hasFallacy,
        fallacyType,
        explanation,
        severity,
        analyzedAt,
        confidence,
      ];

  /// สร้าง copy พร้อมแก้ไขบาง field
  FallacyEntity copyWith({
    String? id,
    String? originalText,
    bool? hasFallacy,
    FallacyType? fallacyType,
    String? explanation,
    FallacySeverity? severity,
    DateTime? analyzedAt,
    double? confidence,
  }) {
    return FallacyEntity(
      id: id ?? this.id,
      originalText: originalText ?? this.originalText,
      hasFallacy: hasFallacy ?? this.hasFallacy,
      fallacyType: fallacyType ?? this.fallacyType,
      explanation: explanation ?? this.explanation,
      severity: severity ?? this.severity,
      analyzedAt: analyzedAt ?? this.analyzedAt,
      confidence: confidence ?? this.confidence,
    );
  }
}