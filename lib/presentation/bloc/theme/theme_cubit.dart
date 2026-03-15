// ไฟล์: theme_cubit.dart
// คำอธิบาย: Cubit สำหรับจัดการ Theme
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Theme Cubit สำหรับจัดการ Dark/Light Mode
class ThemeCubit extends Cubit<ThemeMode> {
  final SharedPreferences _prefs;
  static const String _key = 'is_dark_mode';

  ThemeCubit({
    required SharedPreferences prefs,
  })  : _prefs = prefs,
        super(_getInitialTheme(prefs));

  /// ดึงค่าเริ่มต้นจาก SharedPreferences
  static ThemeMode _getInitialTheme(SharedPreferences prefs) {
    final isDark = prefs.getBool(_key) ?? false;
    return isDark ? ThemeMode.dark : ThemeMode.light;
  }

  /// เปลี่ยน Theme
  Future<void> toggleTheme() async {
    final newMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await _prefs.setBool(_key, newMode == ThemeMode.dark);
    emit(newMode);
  }

  /// ตั้งค่า Theme
  Future<void> setTheme(ThemeMode mode) async {
    await _prefs.setBool(_key, mode == ThemeMode.dark);
    emit(mode);
  }

  /// ตรวจสอบว่าเป็น Dark Mode หรือไม่
  bool get isDarkMode => state == ThemeMode.dark;
}