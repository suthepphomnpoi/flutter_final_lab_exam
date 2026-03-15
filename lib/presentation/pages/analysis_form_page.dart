// ไฟล์: analysis_form_page.dart
// คำอธิบาย: หน้าฟอร์มกรอกข้อความเพื่อวิเคราะห์
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/router/app_router.dart';
import '../../di/injection.dart';
import '../bloc/analyzer/analyzer_bloc.dart';

/// Analysis Form Page
@RoutePage()
class AnalysisFormPage extends StatefulWidget {
  /// ข้อความที่ส่งมาจาก Scanner
  final String? rawText;

  /// Constructor
  const AnalysisFormPage({
    super.key,
    @QueryParam('rawText') this.rawText,
  });

  @override
  State<AnalysisFormPage> createState() => _AnalysisFormPageState();
}

class _AnalysisFormPageState extends State<AnalysisFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.rawText ?? '');
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _analyzeText() {
    if (_formKey.currentState!.validate()) {
      // เรียก BLoC เพื่อวิเคราะห์
      context.read<AnalyzerBloc>().add(
            AnalyzeTextEvent(_textController.text),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AnalyzerBloc, AnalyzerState>(
      listener: (context, state) {
        if (state is AnalyzerSuccess) {
          // นำทางไปหน้า Result พร้อมส่งผลลัพธ์
          context.router.push(ResultRoute(result: state.result));
        } else if (state is AnalyzerError) {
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
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'กรอกข้อความ',
            style: GoogleFonts.sarabun(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: BlocBuilder<AnalyzerBloc, AnalyzerState>(
          builder: (context, state) {
            final isLoading = state is AnalyzerLoading;

            return Stack(
              children: [
                // เนื้อหาหลัก
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // คำอธิบาย
                        Text(
                          'ป้อนข้อความที่ต้องการวิเคราะห์หาตรรกะวิบัติ',
                          style: GoogleFonts.sarabun(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // TextFormField
                        Expanded(
                          child: TextFormField(
                            controller: _textController,
                            maxLines: null,
                            expands: true,
                            enabled: !isLoading,
                            decoration: InputDecoration(
                              hintText: 'วางหรือพิมพ์ข้อความที่นี่...',
                              hintStyle: GoogleFonts.sarabun(),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                            ),
                            style: GoogleFonts.sarabun(),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'กรุณากรอกข้อความ';
                              }
                              if (value.trim().length < 15) {
                                return 'ข้อความต้องมีความยาวอย่างน้อย 15 ตัวอักษร';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ปุ่มวิเคราะห์
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: isLoading ? null : _analyzeText,
                            icon: isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.analytics_outlined),
                            label: Text(
                              isLoading ? 'กำลังวิเคราะห์...' : 'วิเคราะห์',
                              style: GoogleFonts.sarabun(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Loading Overlay
                if (isLoading)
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
                                'กำลังวิเคราะห์ข้อความ...',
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
            );
          },
        ),
      ),
    );
  }
}