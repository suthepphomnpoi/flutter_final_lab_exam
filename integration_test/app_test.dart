// ไฟล์: app_test.dart
// คำอธิบาย: Integration Test สำหรับทดสอบ End-to-End flow
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:logical_fallacy_detector/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('End-to-End Tests', () {
    testWidgets('Flow: เปิดแอป -> ตรวจสอบหน้า Home',
        (WidgetTester tester) async {
      // 1. เปิดแอป
      app.main();
      await tester.pumpAndSettle();

      // 2. ตรวจสอบว่าอยู่หน้า Home
      expect(find.text('ตรวจจับตรรกะวิบัติ'), findsOneWidget);
      expect(find.text('สแกนข้อความ'), findsOneWidget);
    });

    testWidgets('Flow: เปิดแอป -> ไปหน้าสแกน -> พิมพ์ข้อความเอง -> กรอก -> กดวิเคราะห์',
        (WidgetTester tester) async {
      // 1. เปิดแอป
      app.main();
      await tester.pumpAndSettle();

      // 2. กดปุ่ม "สแกนข้อความ" ไปหน้า Scanner
      await tester.tap(find.text('สแกนข้อความ'));
      await tester.pumpAndSettle();

      // 3. ตรวจสอบว่าอยู่หน้า Scanner (มีตัวเลือก 3 แบบ)
      expect(find.text('ถ่ายรูป'), findsOneWidget);
      expect(find.text('เลือกรูปภาพ'), findsOneWidget);
      expect(find.text('พิมพ์ข้อความเอง'), findsOneWidget);

      // 4. เลือก "พิมพ์ข้อความเอง"
      await tester.tap(find.text('พิมพ์ข้อความเอง'));
      await tester.pumpAndSettle();

      // 5. ตรวจสอบว่าอยู่หน้า Form
      expect(find.byType(TextFormField), findsOneWidget);

      // 6. ทดสอบ Validation - กดวิเคราะห์โดยไม่กรอกข้อความ
      await tester.tap(find.text('วิเคราะห์'));
      await tester.pumpAndSettle();

      // 7. ตรวจสอบ error message
      expect(find.text('กรุณากรอกข้อความ'), findsOneWidget);
    });

    testWidgets('Flow: กรอกข้อความที่ถูกต้องและกดวิเคราะห์',
        (WidgetTester tester) async {
      // เปิดแอป
      app.main();
      await tester.pumpAndSettle();

      // ไปหน้าสแกน
      await tester.tap(find.text('สแกนข้อความ'));
      await tester.pumpAndSettle();

      // ไปหน้ากรอกข้อความ
      await tester.tap(find.text('พิมพ์ข้อความเอง'));
      await tester.pumpAndSettle();

      // กรอกข้อความที่ถูกต้อง
      const testText = 'ทุกคนบนโลกนี้เชื่อว่าโลกแบน ดังนั้นมันต้องเป็นจริง';
      await tester.enterText(find.byType(TextFormField), testText);
      await tester.pump();

      // กดวิเคราะห์
      await tester.tap(find.text('วิเคราะห์'));
      await tester.pumpAndSettle();

      // รอให้วิเคราะห์ (อาจเป็น Loading หรือ Error ถ้าไม่มี API key)
      // ใน CI/CD ที่ไม่มี API key จะเข้า Error state ซึ่งเป็นพฤติกรรมที่ถูกต้อง
    });

    testWidgets('Flow: นำทางไปหน้าประวัติ', (WidgetTester tester) async {
      // เปิดแอป
      app.main();
      await tester.pumpAndSettle();

      // ไปหน้าประวัติ
      await tester.tap(find.text('ประวัติการวิเคราะห์'));
      await tester.pumpAndSettle();

      // ตรวจสอบว่าอยู่หน้าประวัติ
      expect(find.text('ยังไม่มีประวัติการวิเคราะห์'), findsOneWidget);
    });

    testWidgets('Flow: นำทางไปหน้าตั้งค่า', (WidgetTester tester) async {
      // เปิดแอป
      app.main();
      await tester.pumpAndSettle();

      // ไปหน้าตั้งค่า
      await tester.tap(find.text('ตั้งค่า'));
      await tester.pumpAndSettle();

      // ตรวจสอบว่ามีตัวเลือก Dark Mode
      expect(find.text('โหมดมืด'), findsOneWidget);
    });
  });
}