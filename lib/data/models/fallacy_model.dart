// ไฟล์: fallacy_model.dart
// คำอธิบาย: Data Model สำหรับ Fallacy พร้อม Freezed
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/fallacy_entity.dart';

part 'fallacy_model.freezed.dart';
part 'fallacy_model.g.dart';

/// Data Model สำหรับ Fallacy
@freezed
class FallacyModel with _$FallacyModel {
  const factory FallacyModel({
    required String id,
    required String originalText,
    required bool hasFallacy,
    required String fallacyType,
    required String explanation,
    required String severity,
    required DateTime analyzedAt,
    @JsonKey(defaultValue: 1.0) @Default(1.0) double confidence,
  }) = _FallacyModel;

  factory FallacyModel.fromJson(Map<String, dynamic> json) =>
      _$FallacyModelFromJson(json);
}

/// Extension สำหรับแปลง FallacyModel เป็น FallacyEntity
extension FallacyModelExtension on FallacyModel {
  /// แปลงเป็น Domain Entity
  FallacyEntity toEntity() {
    return FallacyEntity(
      id: id,
      originalText: originalText,
      hasFallacy: hasFallacy,
      fallacyType: FallacyTypeExtension.fromString(fallacyType),
      explanation: explanation,
      severity: FallacySeverityExtension.fromString(severity),
      analyzedAt: analyzedAt,
      confidence: confidence,
    );
  }
}

/// Extension สำหรับแปลง FallacyEntity เป็น FallacyModel
extension FallacyEntityExtension on FallacyEntity {
  /// แปลงเป็น Data Model
  FallacyModel toModel() {
    return FallacyModel(
      id: id,
      originalText: originalText,
      hasFallacy: hasFallacy,
      fallacyType: fallacyType.name,
      explanation: explanation,
      severity: severity.name,
      analyzedAt: analyzedAt,
      confidence: confidence,
    );
  }
}