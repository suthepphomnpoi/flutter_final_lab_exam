// ไฟล์: analyzer_bloc_test.dart
// คำอธิบาย: Unit Test สำหรับ AnalyzerBloc
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:logical_fallacy_detector/core/errors/failures.dart';
import 'package:logical_fallacy_detector/domain/entities/fallacy_entity.dart';
import 'package:logical_fallacy_detector/domain/usecases/analyze_fallacy_usecase.dart';
import 'package:logical_fallacy_detector/presentation/bloc/analyzer/analyzer_bloc.dart';

/// Mock class สำหรับ AnalyzeFallacyUseCase
class MockAnalyzeFallacyUseCase extends Mock implements AnalyzeFallacyUseCase {}

void main() {
  late AnalyzerBloc analyzerBloc;
  late MockAnalyzeFallacyUseCase mockUseCase;

  // ต้อง register fallback value สำหรับ AnalyzeFallacyParams
  setUpAll(() {
    registerFallbackValue(const AnalyzeFallacyParams(text: ''));
  });

  setUp(() {
    mockUseCase = MockAnalyzeFallacyUseCase();
    analyzerBloc = AnalyzerBloc(analyzeFallacyUseCase: mockUseCase);
  });

  tearDown(() {
    analyzerBloc.close();
  });

  group('AnalyzerBloc', () {
    const testText = 'ทุกคนเชื่อว่าโลกแบน ก็ต้องเป็นจริงสิ';
    final testFallacy = FallacyEntity(
      id: 'test-id',
      originalText: testText,
      hasFallacy: true,
      fallacyType: FallacyType.bandwagon,
      explanation: 'นี่คือตรรกะวิบัติแบบ Bandwagon',
      severity: FallacySeverity.moderate,
      confidence: 0.85,
      analyzedAt: DateTime(2026, 1, 1),
    );

    test('สถานะเริ่มต้นควรเป็น AnalyzerInitial', () {
      expect(analyzerBloc.state, equals(AnalyzerInitial()));
    });

    group('AnalyzeTextEvent', () {
      test('ควรเปลี่ยนสถานะเป็น AnalyzerSuccess เมื่อวิเคราะห์สำเร็จ', () async {
        // Arrange
        when(() => mockUseCase(any()))
            .thenAnswer((_) async => Right(testFallacy));

        // Act
        analyzerBloc.add(const AnalyzeTextEvent(testText));
        await Future.delayed(const Duration(milliseconds: 100));

        // Assert
        expect(analyzerBloc.state, isA<AnalyzerSuccess>());
        final successState = analyzerBloc.state as AnalyzerSuccess;
        expect(successState.result.originalText, equals(testText));
        expect(successState.result.hasFallacy, isTrue);
        expect(successState.result.fallacyType, equals(FallacyType.bandwagon));
      });

      test('ควรเปลี่ยนสถานะเป็น AnalyzerError เมื่อวิเคราะห์ล้มเหลว', () async {
        // Arrange
        const failure = ServerFailure('เกิดข้อผิดพลาดจากเซิร์ฟเวอร์');
        when(() => mockUseCase(any()))
            .thenAnswer((_) async => const Left(failure));

        // Act
        analyzerBloc.add(const AnalyzeTextEvent(testText));
        await Future.delayed(const Duration(milliseconds: 100));

        // Assert
        expect(analyzerBloc.state, isA<AnalyzerError>());
        final errorState = analyzerBloc.state as AnalyzerError;
        expect(errorState.message, contains('เกิดข้อผิดพลาด'));
      });

      test('ควรเรียก UseCase ด้วยข้อความที่ถูกต้อง', () async {
        // Arrange
        when(() => mockUseCase(any()))
            .thenAnswer((_) async => Right(testFallacy));

        // Act
        analyzerBloc.add(const AnalyzeTextEvent(testText));
        await Future.delayed(const Duration(milliseconds: 100));

        // Assert
        verify(() => mockUseCase(const AnalyzeFallacyParams(text: testText))).called(1);
      });
    });

    group('ResetAnalyzerEvent', () {
      test('ควรรีเซ็ตสถานะกลับเป็น AnalyzerInitial', () async {
        // Arrange - สร้างสถานะที่ไม่ใช่ initial ก่อน
        when(() => mockUseCase(any()))
            .thenAnswer((_) async => Right(testFallacy));
        analyzerBloc.add(const AnalyzeTextEvent(testText));
        await Future.delayed(const Duration(milliseconds: 100));

        // Act
        analyzerBloc.add(ResetAnalyzerEvent());
        await Future.delayed(const Duration(milliseconds: 50));

        // Assert
        expect(analyzerBloc.state, equals(AnalyzerInitial()));
      });
    });

    group('State Transitions', () {
      test('ควรเปลี่ยนสถานะตามลำดับ: Initial -> Loading -> Success', () async {
        // Arrange
        final states = <AnalyzerState>[];
        analyzerBloc.stream.listen((state) => states.add(state));
        when(() => mockUseCase(any()))
            .thenAnswer((_) async => Right(testFallacy));

        // Act
        analyzerBloc.add(const AnalyzeTextEvent(testText));
        await Future.delayed(const Duration(milliseconds: 200));

        // Assert
        expect(states.length, greaterThanOrEqualTo(2));
        expect(states.first, isA<AnalyzerLoading>());
        expect(states.last, isA<AnalyzerSuccess>());
      });
    });
  });
}