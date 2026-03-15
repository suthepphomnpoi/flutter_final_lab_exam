// ไฟล์: history_page.dart
// คำอธิบาย: หน้าประวัติการวิเคราะห์ — ดึงข้อมูลจาก UseCase จริง
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../core/router/app_router.dart';
import '../../di/injection.dart';
import '../../domain/entities/fallacy_entity.dart';
import '../../domain/usecases/analyze_fallacy_usecase.dart';
import '../../core/usecases/usecase.dart';

/// History Page
@RoutePage()
class HistoryPage extends StatefulWidget {
  /// Constructor
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<FallacyEntity> _historyItems = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await getIt<GetHistoryUseCase>()(NoParams());

    result.fold(
      (failure) {
        setState(() {
          _isLoading = false;
          _errorMessage = failure.message;
        });
      },
      (items) {
        setState(() {
          _isLoading = false;
          _historyItems = items;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'ประวัติการวิเคราะห์',
          style: GoogleFonts.sarabun(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorState(context)
              : _historyItems.isEmpty
                  ? _buildEmptyState(context)
                  : _buildHistoryList(context),
    );
  }

  Widget _buildErrorState(BuildContext context) {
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
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadHistory,
            child: Text('ลองใหม่', style: GoogleFonts.sarabun()),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'ยังไม่มีประวัติการวิเคราะห์',
            style: GoogleFonts.sarabun(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'เริ่มสแกนข้อความเพื่อวิเคราะห์ตรรกะวิบัติ',
            style: GoogleFonts.sarabun(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _historyItems.length,
      itemBuilder: (context, index) {
        final item = _historyItems[index];
        return _buildHistoryCard(context, item);
      },
    );
  }

  Widget _buildHistoryCard(BuildContext context, FallacyEntity item) {
    final color = _getSeverityColor(item.severity);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          // ส่ง entity ทั้งตัวไปหน้า Detail
          context.router.push(DetailRoute(id: item.id));
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Hero widget สำหรับ animation (Explicit Animation)
              Hero(
                tag: 'fallacy_icon_${item.id}',
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getSeverityIcon(item.severity),
                    color: color,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.fallacyType.thaiName,
                      style: GoogleFonts.sarabun(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _truncateText(item.originalText, 50),
                      style: GoogleFonts.sarabun(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatDate(item.analyzedAt),
                      style: GoogleFonts.sarabun(
                        fontSize: 11,
                        color: Colors.grey[500],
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

  String _truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  String _formatDate(DateTime date) {
    final formatter = DateFormat('dd/MM/yyyy HH:mm');
    return formatter.format(date);
  }
}