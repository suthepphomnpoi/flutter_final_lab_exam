// ไฟล์: result_page.dart
// คำอธิบาย: หน้าแสดงผลการวิเคราะห์ (Fallacy + Sentiment)
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../di/injection.dart';
import '../../domain/entities/fallacy_entity.dart';
import '../../domain/entities/sentiment_entity.dart';
import '../bloc/sentiment/sentiment_bloc.dart';

/// Result Page
@RoutePage()
class ResultPage extends StatelessWidget {
  /// ผลการวิเคราะห์ตรรกะวิบัติ
  final FallacyEntity result;

  /// Constructor
  const ResultPage({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<SentimentBloc>()
        ..add(AnalyzeSentiment(text: result.originalText)),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'ผลการวิเคราะห์',
            style: GoogleFonts.sarabun(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // การ์ดผลลัพธ์ Fallacy พร้อม AnimatedContainer
              _buildFallacyCard(),
              const SizedBox(height: 16),

              // การ์ดผล Sentiment
              BlocBuilder<SentimentBloc, SentimentState>(
                builder: (context, state) {
                  return _buildSentimentCard(state);
                },
              ),
              const SizedBox(height: 24),

              // ข้อความต้นฉบับ
              _buildSectionCard(
                title: 'ข้อความต้นฉบับ',
                icon: Icons.text_fields,
                child: Text(
                  result.originalText,
                  style: GoogleFonts.sarabun(
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // คำอธิบาย
              _buildSectionCard(
                title: 'คำอธิบายตรรกะวิบัติ',
                icon: Icons.lightbulb_outline,
                child: Text(
                  result.explanation,
                  style: GoogleFonts.sarabun(fontSize: 14),
                ),
              ),
              const SizedBox(height: 16),

              // ระดับความรุนแรง
              _buildSectionCard(
                title: 'ระดับความรุนแรง',
                icon: Icons.bar_chart_outlined,
                child: _buildSeverityIndicator(result.severity),
              ),
              const SizedBox(height: 32),

              // ปุ่มกลับหน้าหลัก
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.router.popUntilRoot();
                  },
                  icon: const Icon(Icons.home_outlined),
                  label: Text(
                    'กลับหน้าหลัก',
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
    );
  }

  /// สร้างการ์ด Fallacy
  Widget _buildFallacyCard() {
    final (Color bgColor, Color borderColor, Color textColor, Color iconColor) =
        _getSeverityColors(result.severity, result.hasFallacy);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: borderColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            result.hasFallacy
                ? Icons.warning_amber_rounded
                : Icons.check_circle_outline,
            size: 64,
            color: iconColor,
          ),
          const SizedBox(height: 16),
          Text(
            result.hasFallacy ? 'พบตรรกะวิบัติ!' : 'ไม่พบตรรกะวิบัติ',
            style: GoogleFonts.sarabun(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          if (result.hasFallacy) ...[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: textColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                result.fallacyType.thaiName,
                style: GoogleFonts.sarabun(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// สร้างการ์ด Sentiment
  Widget _buildSentimentCard(SentimentState state) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _getSentimentBackgroundColor(state),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _getSentimentBorderColor(state),
        ),
        boxShadow: [
          BoxShadow(
            color: _getSentimentBorderColor(state).withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.psychology_outlined,
                size: 20,
                color: Colors.grey[600],
              ),
              const SizedBox(width: 8),
              Text(
                'วิเคราะห์อารมณ์',
                style: GoogleFonts.sarabun(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (state is SentimentLoading) ...[
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(height: 8),
            Text(
              'กำลังวิเคราะห์อารมณ์...',
              style: GoogleFonts.sarabun(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ] else if (state is SentimentSuccess) ...[
            _buildSentimentContent(state.sentiment),
          ] else if (state is SentimentError) ...[
            Icon(
              Icons.error_outline,
              size: 40,
              color: Colors.red[400],
            ),
            const SizedBox(height: 8),
            Text(
              'ไม่สามารถวิเคราะห์อารมณ์ได้',
              style: GoogleFonts.sarabun(
                fontSize: 14,
                color: Colors.red[400],
              ),
            ),
          ] else ...[
            Icon(
              Icons.sentiment_neutral_outlined,
              size: 40,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 8),
            Text(
              'รอวิเคราะห์อารมณ์',
              style: GoogleFonts.sarabun(
                fontSize: 14,
                color: Colors.grey[500],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// สร้างเนื้อหา Sentiment
  Widget _buildSentimentContent(SentimentEntity sentiment) {
    final (icon, color) = _getSentimentIconAndColor(sentiment.sentimentType);

    return Column(
      children: [
        Icon(
          icon,
          size: 48,
          color: color,
        ),
        const SizedBox(height: 12),
        Text(
          sentiment.sentimentType.thaiName,
          style: GoogleFonts.sarabun(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 8),
        // แถบคะแนน
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.sentiment_very_dissatisfied, size: 16, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: LinearProgressIndicator(
                value: (sentiment.score + 1) / 2, // แปลง -1,1 เป็น 0,1
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.sentiment_very_satisfied, size: 16, color: Colors.green),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'คะแนน: ${sentiment.score.toStringAsFixed(2)}',
          style: GoogleFonts.sarabun(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        if (sentiment.emotions.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: sentiment.emotions.map((emotion) {
              return Chip(
                label: Text(
                  emotion,
                  style: GoogleFonts.sarabun(fontSize: 12),
                ),
                backgroundColor: color.withOpacity(0.1),
                side: BorderSide.none,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 12),
        Text(
          sentiment.explanation,
          style: GoogleFonts.sarabun(
            fontSize: 13,
            color: Colors.grey[700],
          ),
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  /// กำหนดไอคอนและสีตามประเภทอารมณ์
  (IconData, Color) _getSentimentIconAndColor(SentimentType type) {
    switch (type) {
      case SentimentType.positive:
        return (Icons.sentiment_very_satisfied, Colors.green);
      case SentimentType.negative:
        return (Icons.sentiment_very_dissatisfied, Colors.red);
      case SentimentType.neutral:
        return (Icons.sentiment_neutral, Colors.grey);
      case SentimentType.mixed:
        return (Icons.sentiment_satisfied_alt, Colors.purple);
    }
  }

  /// กำหนดสีพื้นหลังตามสถานะ Sentiment
  Color _getSentimentBackgroundColor(SentimentState state) {
    if (state is SentimentSuccess) {
      switch (state.sentiment.sentimentType) {
        case SentimentType.positive:
          return Colors.green.shade50;
        case SentimentType.negative:
          return Colors.red.shade50;
        case SentimentType.neutral:
          return Colors.grey.shade50;
        case SentimentType.mixed:
          return Colors.purple.shade50;
      }
    }
    return Colors.grey.shade50;
  }

  /// กำหนดสีขอบตามสถานะ Sentiment
  Color _getSentimentBorderColor(SentimentState state) {
    if (state is SentimentSuccess) {
      switch (state.sentiment.sentimentType) {
        case SentimentType.positive:
          return Colors.green.shade200;
        case SentimentType.negative:
          return Colors.red.shade200;
        case SentimentType.neutral:
          return Colors.grey.shade300;
        case SentimentType.mixed:
          return Colors.purple.shade200;
      }
    }
    return Colors.grey.shade200;
  }

  /// สร้างการ์ดสำหรับแต่ละ section
  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: GoogleFonts.sarabun(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  /// สร้างตัวบ่งชี้ระดับความรุนแรง
  Widget _buildSeverityIndicator(FallacySeverity severity) {
    final levels = [
      FallacySeverity.normal,
      FallacySeverity.mild,
      FallacySeverity.moderate,
      FallacySeverity.severe
    ];
    final currentIndex = levels.indexOf(severity);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(4, (index) {
            final isActive = index <= currentIndex;
            return Expanded(
              child: Container(
                height: 8,
                margin: EdgeInsets.only(right: index < 3 ? 8 : 0),
                decoration: BoxDecoration(
                  color:
                      isActive ? _getSeverityColorForIndex(index) : Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Text(
          'ระดับ: ${severity.thaiName}',
          style: GoogleFonts.sarabun(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: _getSeverityColorForIndex(currentIndex),
          ),
        ),
      ],
    );
  }

  /// กำหนดสีตาม index
  Color _getSeverityColorForIndex(int index) {
    switch (index) {
      case 0:
        return Colors.green;
      case 1:
        return Colors.yellow.shade700;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// กำหนดสีตาม severity
  (Color, Color, Color, Color) _getSeverityColors(
      FallacySeverity severity, bool hasFallacy) {
    if (!hasFallacy) {
      return (
        Colors.green.shade50,
        Colors.green.shade200,
        Colors.green.shade700,
        Colors.green.shade600,
      );
    }

    switch (severity) {
      case FallacySeverity.normal:
        return (
          Colors.green.shade50,
          Colors.green.shade200,
          Colors.green.shade700,
          Colors.green.shade600,
        );
      case FallacySeverity.mild:
        return (
          Colors.yellow.shade50,
          Colors.yellow.shade200,
          Colors.yellow.shade800,
          Colors.yellow.shade600,
        );
      case FallacySeverity.moderate:
        return (
          Colors.orange.shade50,
          Colors.orange.shade200,
          Colors.orange.shade700,
          Colors.orange.shade600,
        );
      case FallacySeverity.severe:
        return (
          Colors.red.shade50,
          Colors.red.shade200,
          Colors.red.shade700,
          Colors.red.shade600,
        );
    }
  }
}