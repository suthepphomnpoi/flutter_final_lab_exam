// ไฟล์: main.dart
// คำอธิบาย: Entry point ของแอปพลิเคชัน
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/router/app_router.dart';
import 'di/injection.dart';
import 'presentation/bloc/analyzer/analyzer_bloc.dart';
import 'presentation/bloc/scanner/scanner_bloc.dart';
import 'presentation/bloc/theme/theme_cubit.dart';

void main() async {
  // ต้องการสำหรับ async calls ใน main
  WidgetsFlutterBinding.ensureInitialized();

  // โหลด environment variables
  await dotenv.load(fileName: '.env');
  print('โหลด .env สำเร็จ');

  // เริ่มต้น Dependency Injection
  await initializeDependencies();

  // รันแอป
  runApp(const LogicalFallacyDetectorApp());
}

/// Main Application Widget
class LogicalFallacyDetectorApp extends StatelessWidget {
  const LogicalFallacyDetectorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // ให้ BLoCs ทั้งหมดที่จำเป็น
        BlocProvider<AnalyzerBloc>(
          create: (context) => getIt<AnalyzerBloc>(),
        ),
        BlocProvider<ScannerBloc>(
          create: (context) => getIt<ScannerBloc>(),
        ),
        BlocProvider<ThemeCubit>.value(
          value: getIt<ThemeCubit>(),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            // ชื่อแอป
            title: 'Logical Fallacy Detector',

            // ปิด debug banner
            debugShowCheckedModeBanner: false,

            // ตั้งค่า Theme
            theme: _buildLightTheme(),

            // ตั้งค่า Dark Theme
            darkTheme: _buildDarkTheme(),

            // ใช้ Theme จาก Cubit
            themeMode: themeMode,

            // ใช้ AutoRouter
            routerConfig: getIt<AppRouter>().config(),
          );
        },
      ),
    );
  }

  /// สร้าง Light Theme
  ThemeData _buildLightTheme() {
    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF2563EB), // Blue 600
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: const Color(0xFFF8FAFC),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Color(0xFF1E293B),
      ),
      cardTheme: const CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        color: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFF2563EB),
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEF4444)),
        ),
      ),
    );

    // ใช้ Google Fonts Sarabun
    return baseTheme.copyWith(
      textTheme: GoogleFonts.sarabunTextTheme(baseTheme.textTheme),
    );
  }

  /// สร้าง Dark Theme
  ThemeData _buildDarkTheme() {
    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF3B82F6), // Blue 500
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF0F172A),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      cardTheme: const CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
        color: Color(0xFF1E293B),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1E293B),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF334155)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: Color(0xFF3B82F6),
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEF4444)),
        ),
      ),
    );

    // ใช้ Google Fonts Sarabun
    return baseTheme.copyWith(
      textTheme: GoogleFonts.sarabunTextTheme(baseTheme.textTheme),
    );
  }
}