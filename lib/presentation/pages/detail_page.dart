// ไฟล์: detail_page.dart
// คำอธิบาย: หน้ารายละเอียดผลการวิเคราะห์ — ดึงข้อมูลจาก UseCase จริง
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../di/injection.dart';
import '../../domain/entities/fallacy_entity.dart';
import '../../domain/usecases/analyze_fallacy_usecase.dart';

/// Detail Page
@RoutePage()
class DetailPage extends StatefulWidget {
  /// ID ของผลการวิเคราะห์
  final String id;

  /// Constructor
  const DetailPage({
    super.key,
    @PathParam('id') required this.id,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  FallacyEntity? _data;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await getIt<GetAnalysisByIdUseCase>()(
      GetAnalysisByIdParams(id: widget.id),
    );

    result.fold(
      (failure) {
        setState(() {
          _isLoading = false;
          _errorMessage = failure.message;
        });
      },
      (entity) {
        setState(() {
          _isLoading = false;
          _data = entity;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'รายละเอียด',
          style: GoogleFonts.sarabun(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorState()
              : _data != null
                  ? _buildContent(_data!)
                  : const SizedBox.shrink(),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
          const SizedBox(height: 16),
          Text(
            _errorMessage!,
            style: GoogleFonts.sarabun(fontSize: 16, color: Colors.red[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildContent(FallacyEntity data) {
    final color = _getSeverityColor(data.severity);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero widget สำหรับ Explicit Animation ข้ามหน้า
          Center(
            child: Hero(
              tag: 'fallacy_icon_${data.id}',
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getSeverityIcon(data.severity),
                  size: 40,
                  color: color,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ประเภท
          Center(
            child: Text(
              data.fallacyType.thaiName,
              style: GoogleFonts.sarabun(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),

          // วันที่วิเคราะห์
          Center(
            child: Text(
              _formatDate(data.analyzedAt),
              style: GoogleFonts.sarabun(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ข้อความต้นฉบับ
          _buildSection(
            title: 'ข้อความต้นฉบับ',
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                data.originalText,
                style: GoogleFonts.sarabun(fontSize: 14),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // คำอธิบาย
          _buildSection(
            title: 'คำอธิบาย',
            child: Text(
              data.explanation,
              style: GoogleFonts.sarabun(fontSize: 14),
            ),
          ),
          const SizedBox(height: 16),

          // ระดับความรุนแรง
          _buildSection(
            title: 'ระดับความรุนแรง',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                data.severity.thaiName,
                style: GoogleFonts.sarabun(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ความมั่นใจ
          _buildSection(
            title: 'ความมั่นใจ',
            child: Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: data.confidence,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${(data.confidence * 100).toStringAsFixed(0)}%',
                  style: GoogleFonts.sarabun(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // ปุ่มลบ
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showDeleteDialog(context),
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              label: Text(
                'ลบผลการวิเคราะห์นี้',
                style: GoogleFonts.sarabun(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                side: const BorderSide(color: Colors.red),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.sarabun(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  Color _getSeverityColor(FallacySeverity severity) {
    switch (severity) {
      case FallacySeverity.severe:
        return Colors.red;
      case FallacySeverity.moderate:
        return Colors.orange;
      case FallacySeverity.mild:
        return Colors.amber;
      case FallacySeverity.normal:
        return Colors.green;
    }
  }

  IconData _getSeverityIcon(FallacySeverity severity) {
    switch (severity) {
      case FallacySeverity.severe:
        return Icons.dangerous_outlined;
      case FallacySeverity.moderate:
        return Icons.warning_amber_outlined;
      case FallacySeverity.mild:
        return Icons.info_outline;
      case FallacySeverity.normal:
        return Icons.check_circle_outline;
    }
  }

  String _formatDate(DateTime date) {
    final formatter = DateFormat('dd/MM/yyyy HH:mm');
    return formatter.format(date);
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'ลบผลการวิเคราะห์',
          style: GoogleFonts.sarabun(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'คุณแน่ใจหรือไม่ที่จะลบผลการวิเคราะห์นี้?',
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
              // ลบข้อมูลจากฐานข้อมูลจริง
              final deleteUseCase = getIt<DeleteAnalysisUseCase>();
              await deleteUseCase(DeleteAnalysisParams(id: widget.id));
              if (mounted) {
                context.router.maybePop();
              }
            },
            child: Text(
              'ลบ',
              style: GoogleFonts.sarabun(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}