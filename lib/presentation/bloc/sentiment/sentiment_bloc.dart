// ไฟล์: sentiment_bloc.dart
// คำอธิบาย: BLoC สำหรับจัดการสถานะการวิเคราะห์อารมณ์
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/sentiment_entity.dart';
import '../../../domain/usecases/analyze_sentiment_usecase.dart';

/// Events สำหรับ SentimentBloc
abstract class SentimentEvent extends Equatable {
  const SentimentEvent();

  @override
  List<Object?> get props => [];
}

/// Event สำหรับเริ่มวิเคราะห์อารมณ์
class AnalyzeSentiment extends SentimentEvent {
  final String text;

  const AnalyzeSentiment({required this.text});

  @override
  List<Object?> get props => [text];
}

/// Event สำหรับรีเซ็ตสถานะ
class ResetSentiment extends SentimentEvent {
  const ResetSentiment();
}

/// States สำหรับ SentimentBloc
abstract class SentimentState extends Equatable {
  const SentimentState();

  @override
  List<Object?> get props => [];
}

/// State เริ่มต้น
class SentimentInitial extends SentimentState {
  const SentimentInitial();
}

/// State กำลังโหลด
class SentimentLoading extends SentimentState {
  const SentimentLoading();
}

/// State วิเคราะห์สำเร็จ
class SentimentSuccess extends SentimentState {
  final SentimentEntity sentiment;

  const SentimentSuccess({required this.sentiment});

  @override
  List<Object?> get props => [sentiment];
}

/// State เกิดข้อผิดพลาด
class SentimentError extends SentimentState {
  final String message;

  const SentimentError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// BLoC สำหรับจัดการการวิเคราะห์อารมณ์
class SentimentBloc extends Bloc<SentimentEvent, SentimentState> {
  final AnalyzeSentimentUseCase _analyzeSentimentUseCase;

  SentimentBloc({
    required AnalyzeSentimentUseCase analyzeSentimentUseCase,
  })  : _analyzeSentimentUseCase = analyzeSentimentUseCase,
        super(const SentimentInitial()) {
    on<AnalyzeSentiment>(_onAnalyzeSentiment);
    on<ResetSentiment>(_onResetSentiment);
  }

  /// จัดการ event AnalyzeSentiment
  Future<void> _onAnalyzeSentiment(
    AnalyzeSentiment event,
    Emitter<SentimentState> emit,
  ) async {
    emit(const SentimentLoading());
    print('เริ่มวิเคราะห์อารมณ์: ${event.text.substring(0, event.text.length > 50 ? 50 : event.text.length)}...');

    final result = await _analyzeSentimentUseCase(
      AnalyzeSentimentParams(text: event.text),
    );

    result.fold(
      (failure) {
        print('วิเคราะห์อารมณ์ล้มเหลว: ${failure.message}');
        emit(SentimentError(message: failure.message));
      },
      (sentiment) {
        print('วิเคราะห์อารมณ์สำเร็จ: ${sentiment.sentimentType.thaiName}');
        emit(SentimentSuccess(sentiment: sentiment));
      },
    );
  }

  /// จัดการ event ResetSentiment
  void _onResetSentiment(
    ResetSentiment event,
    Emitter<SentimentState> emit,
  ) {
    emit(const SentimentInitial());
  }
}