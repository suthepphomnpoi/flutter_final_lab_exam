// ไฟล์: settings_page.dart
// คำอธิบาย: หน้าตั้งค่าแอป
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/usecases/usecase.dart';
import '../../di/injection.dart';
import '../../domain/usecases/analyze_fallacy_usecase.dart';
import '../bloc/theme/theme_cubit.dart';

/// Settings Page
@RoutePage()
class SettingsPage extends StatelessWidget {
  /// Constructor
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      bloc: getIt<ThemeCubit>(),
      builder: (context, themeMode) {
        final isDarkMode = themeMode == ThemeMode.dark;
        
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'ตั้งค่า',
              style: GoogleFonts.sarabun(fontWeight: FontWeight.bold),
            ),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // หมวดการแสดงผล
              _buildSectionHeader('การแสดงผล'),
              _buildSettingsCard(
                children: [
                  _buildSwitchTile(
                    icon: Icons.dark_mode_outlined,
                    title: 'โหมดมืด',
                    subtitle: 'เปลี่ยนเป็นธีมสีเข้ม',
                    value: isDarkMode,
                    onChanged: (value) {
                      getIt<ThemeCubit>().toggleTheme();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // หมวด AI
              _buildSectionHeader('การตั้งค่า AI'),
              _buildSettingsCard(
                children: [
                  _buildInfoTile(
                    icon: Icons.translate_outlined,
                    title: 'ภาษาการตอบกลับ',
                    subtitle: 'AI จะตอบกลับเป็นภาษาไทย',
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // หมวดข้อมูล
              _buildSectionHeader('ข้อมูล'),
              _buildSettingsCard(
                children: [
                  _buildNavigationTile(
                    icon: Icons.info_outline,
                    title: 'เกี่ยวกับแอป',
                    subtitle: 'เวอร์ชัน 1.0.0',
                    onTap: () {
                      _showAboutDialog(context);
                    },
                  ),
                  _buildDivider(),
                  _buildNavigationTile(
                    icon: Icons.privacy_tip_outlined,
                    title: 'นโยบายความเป็นส่วนตัว',
                    subtitle: 'ดูนโยบายความเป็นส่วนตัว',
                    onTap: () {
                      // TODO: Open privacy policy
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // หมวดการจัดการข้อมูล
              _buildSectionHeader('การจัดการข้อมูล'),
              _buildSettingsCard(
                children: [
                  _buildNavigationTile(
                    icon: Icons.delete_outline,
                    title: 'ล้างประวัติการวิเคราะห์',
                    subtitle: 'ลบข้อมูลทั้งหมดในเครื่อง',
                    onTap: () {
                      _showClearDataDialog(context);
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: GoogleFonts.sarabun(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.grey[600],
        ),
      ),
    );
  }

  Widget _buildSettingsCard({required List<Widget> children}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(
        title,
        style: GoogleFonts.sarabun(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.sarabun(fontSize: 12, color: Colors.grey[600]),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(
        title,
        style: GoogleFonts.sarabun(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.sarabun(fontSize: 12, color: Colors.grey[600]),
      ),
      trailing: Icon(Icons.check, color: Colors.green[600]),
    );
  }

  Widget _buildNavigationTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(
        title,
        style: GoogleFonts.sarabun(fontWeight: FontWeight.w500),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.sarabun(fontSize: 12, color: Colors.grey[600]),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, indent: 56);
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'เกี่ยวกับแอป',
          style: GoogleFonts.sarabun(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Logical Fallacy Detector',
              style: GoogleFonts.sarabun(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'แอปสแกนและจับโป๊ะตรรกะวิบัติ',
              style: GoogleFonts.sarabun(),
            ),
            const SizedBox(height: 8),
            Text(
              'เวอร์ชัน 1.0.0',
              style: GoogleFonts.sarabun(color: Colors.grey[600]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'ปิด',
              style: GoogleFonts.sarabun(),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'ล้างข้อมูล',
          style: GoogleFonts.sarabun(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'คุณแน่ใจหรือไม่ที่จะล้างประวัติการวิเคราะห์ทั้งหมด?',
          style: GoogleFonts.sarabun(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'ยกเลิก',
              style: GoogleFonts.sarabun(),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              // ล้างแคชผ่าน UseCase
              final clearCache = getIt<ClearCacheUseCase>();
              await clearCache(NoParams());
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'ล้างข้อมูลเรียบร้อยแล้ว',
                    style: GoogleFonts.sarabun(),
                  ),
                ),
              );
            },
            child: Text(
              'ล้างข้อมูล',
              style: GoogleFonts.sarabun(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}