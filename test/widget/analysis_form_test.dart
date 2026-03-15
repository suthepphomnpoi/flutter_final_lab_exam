// ไฟล์: analysis_form_test.dart
// คำอธิบาย: Widget Test สำหรับ AnalysisFormPage
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';

import 'package:logical_fallacy_detector/domain/entities/fallacy_entity.dart';

import 'package:logical_fallacy_detector/presentation/pages/analysis_form_page.dart';
import 'package:logical_fallacy_detector/presentation/bloc/analyzer/analyzer_bloc.dart';
import 'package:logical_fallacy_detector/domain/usecases/analyze_fallacy_usecase.dart';

/// Mock class สำหรับ AnalyzeFallacyUseCase
class MockAnalyzeFallacyUseCase extends Mock implements AnalyzeFallacyUseCase {}

void main() {
  late MockAnalyzeFallacyUseCase mockUseCase;
  late AnalyzerBloc analyzerBloc;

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

  group('AnalysisFormPage Widget Tests', () {
    /// Helper function เพื่อสร้าง widget สำหรับทดสอบ
    Widget createTestWidget() {
      return MaterialApp(
        theme: ThemeData(
          textTheme: GoogleFonts.sarabunTextTheme(),
        ),
        home: BlocProvider<AnalyzerBloc>.value(
          value: analyzerBloc,
          child: const AnalysisFormPage(),
        ),
      );
    }

    testWidgets('ควรแสดง TextFormField สำหรับกรอกข้อความ',
        (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(find.byType(TextFormField), findsOneWidget);
    });

    testWidgets('ควรแสดง hintText ใน TextFormField',
        (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(
        find.text('วางหรือพิมพ์ข้อความที่นี่...'),
        findsOneWidget,
      );
    });

    testWidgets('ควรแสดงข้อความ error เมื่อไม่กรอกข้อความ',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act - กดปุ่มวิเคราะห์โดยไม่กรอกข้อความ
      await tester.tap(find.text('วิเคราะห์'));
      await tester.pumpAndSettle();

      // Assert
      expect(
        find.text('กรุณากรอกข้อความ'),
        findsOneWidget,
      );
    });

    testWidgets('ควรแสดงข้อความ error เมื่อกรอกข้อความน้อยกว่า 15 ตัวอักษร',
        (WidgetTester tester) async {
      // Arrange
      await tester.pumpWidget(createTestWidget());

      // Act - กรอกข้อความสั้นๆ
      await tester.enterText(
        find.byType(TextFormField),
        'ข้อความสั้น',
      );
      await tester.tap(find.text('วิเคราะห์'));
      await tester.pumpAndSettle();

      // Assert
      expect(
        find.text('ข้อความต้องมีความยาวอย่างน้อย 15 ตัวอักษร'),
        findsOneWidget,
      );
    });

    testWidgets('ควรไม่แสดง error เมื่อกรอกข้อความถูกต้อง',
        (WidgetTester tester) async {
      // Arrange - stub mock เพื่อ BLoC จะเรียก UseCase เมื่อข้อความผ่าน validation
      when(() => mockUseCase(any())).thenAnswer(
        (_) async => Right(FallacyEntity(
          id: 'test',
          originalText: 'test',
          hasFallacy: false,
          fallacyType: FallacyType.noFallacy,
          explanation: 'ไม่พบตรรกะวิบัติ',
          severity: FallacySeverity.normal,
          analyzedAt: DateTime(2026, 1, 1),
          confidence: 0.9,
        )),
      );
      await tester.pumpWidget(createTestWidget());

      // Act - กรอกข้อความที่ถูกต้อง (>= 15 ตัวอักษร)
      await tester.enterText(
        find.byType(TextFormField),
        'นี่คือข้อความทดสอบที่มีความยาวเพียงพอ',
      );
      await tester.tap(find.text('วิเคราะห์'));
      await tester.pumpAndSettle();

      // Assert - ไม่ควรพบ error message
      expect(
        find.text('ข้อความต้องมีความยาวอย่างน้อย 15 ตัวอักษร'),
        findsNothing,
      );
      expect(
        find.text('กรุณากรอกข้อความ'),
        findsNothing,
      );
    });

    testWidgets('ควรแสดงปุ่มวิเคราะห์',
        (WidgetTester tester) async {
      // Arrange & Act
      await tester.pumpWidget(createTestWidget());

      // Assert
      expect(find.text('วิเคราะห์'), findsOneWidget);
    });
  });
}