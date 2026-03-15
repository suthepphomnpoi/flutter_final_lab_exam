// ไฟล์: scanner_page.dart
// คำอธิบาย: หน้าสแกนข้อความจากกล้อง/รูปภาพ
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/router/app_router.dart';
import '../../di/injection.dart';
import '../bloc/scanner/scanner_bloc.dart';

/// Scanner Page
@RoutePage()
class ScannerPage extends StatelessWidget {
  /// Constructor
  const ScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ScannerBloc>(
      create: (_) => getIt<ScannerBloc>(),
      child: BlocListener<ScannerBloc, ScannerState>(
        listener: (context, state) {
          if (state is ScannerSuccess) {
            // ส่งข้อความที่สแกนได้ไปหน้า AnalysisForm
            context.router.push(AnalysisFormRoute(rawText: state.extractedText));
          } else if (state is ScannerError) {
            // แสดงข้อผิดพลาด
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.message,
                  style: GoogleFonts.sarabun(),
                ),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: BlocBuilder<ScannerBloc, ScannerState>(
          builder: (context, state) {
            final isProcessing =
                state is ScannerPickingImage || state is ScannerScanning;

            return Scaffold(
              appBar: AppBar(
                title: Text(
                  'สแกนข้อความ',
                  style: GoogleFonts.sarabun(fontWeight: FontWeight.bold),
                ),
                centerTitle: true,
              ),
              body: Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // ปุ่มเลือกจากกล้อง
                        _buildOptionCard(
                          context,
                          icon: Icons.camera_alt_outlined,
                          title: 'ถ่ายรูป',
                          subtitle: 'ถ่ายรูปจากกล้องเพื่อสแกนข้อความ',
                          onTap: isProcessing
                              ? null
                              : () {
                                  context
                                      .read<ScannerBloc>()
                                      .add(CaptureImageFromCameraEvent());
                                },
                        ),
                        const SizedBox(height: 16),

                        // ปุ่มเลือกจากแกลเลอรี่
                        _buildOptionCard(
                          context,
                          icon: Icons.photo_library_outlined,
                          title: 'เลือกรูปภาพ',
                          subtitle: 'เลือกรูปจากแกลเลอรี่',
                          onTap: isProcessing
                              ? null
                              : () {
                                  context
                                      .read<ScannerBloc>()
                                      .add(PickImageFromGalleryEvent());
                                },
                        ),
                        const SizedBox(height: 16),

                        // ปุ่มพิมพ์เอง
                        _buildOptionCard(
                          context,
                          icon: Icons.edit_outlined,
                          title: 'พิมพ์ข้อความเอง',
                          subtitle: 'ป้อนข้อความที่ต้องการวิเคราะห์',
                          onTap: isProcessing
                              ? null
                              : () {
                                  context.router.push(AnalysisFormRoute());
                                },
                        ),
                      ],
                    ),
                  ),

                  // Loading Overlay
                  if (isProcessing)
                    Container(
                      color: Colors.black.withOpacity(0.3),
                      child: Center(
                        child: Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const CircularProgressIndicator(),
                                const SizedBox(height: 16),
                                Text(
                                  state is ScannerScanning
                                      ? 'กำลังสแกนข้อความ...'
                                      : 'กำลังเลือกรูปภาพ...',
                                  style: GoogleFonts.sarabun(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildOptionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.sarabun(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.sarabun(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }
}