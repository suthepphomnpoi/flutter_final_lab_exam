// ไฟล์: analyzer_bloc.dart
// คำอธิบาย: BLoC สำหรับการวิเคราะห์ Fallacy
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/fallacy_entity.dart';
import '../../../domain/usecases/analyze_fallacy_usecase.dart';
import '../../../core/errors/failures.dart';

// ==================== Events ====================

/// Base Event สำหรับ AnalyzerBloc
abstract class AnalyzerEvent extends Equatable {
  const AnalyzerEvent();

  @override
  List<Object?> get props => [];
}

/// Event สำหรับเริ่มวิเคราะห์ข้อความ
class AnalyzeTextEvent extends AnalyzerEvent {
  final String text;

  const AnalyzeTextEvent(this.text);

  @override
  List<Object?> get props => [text];
}

/// Event สำหรับรีเซ็ตสถานะ
class ResetAnalyzerEvent extends AnalyzerEvent {}

// ==================== States ====================

/// Base State สำหรับ AnalyzerBloc
abstract class AnalyzerState extends Equatable {
  const AnalyzerState();

  @override
  List<Object?> get props => [];
}

/// State เริ่มต้น
class AnalyzerInitial extends AnalyzerState {}

/// State กำลังวิเคราะห์
class AnalyzerLoading extends AnalyzerState {}

/// State วิเคราะห์สำเร็จ
class AnalyzerSuccess extends AnalyzerState {
  final FallacyEntity result;

  const AnalyzerSuccess(this.result);

  @override
  List<Object?> get props => [result];
}

/// State เกิดข้อผิดพลาด
class AnalyzerError extends AnalyzerState {
  final String message;
  final Failure? failure;

  const AnalyzerError(this.message, {this.failure});

  @override
  List<Object?> get props => [message, failure];
}

// ==================== BLoC ====================

/// BLoC สำหรับจัดการการวิเคราะห์ Fallacy
class AnalyzerBloc extends Bloc<AnalyzerEvent, AnalyzerState> {
  final AnalyzeFallacyUseCase _analyzeFallacyUseCase;

  AnalyzerBloc({
    required AnalyzeFallacyUseCase analyzeFallacyUseCase,
  })  : _analyzeFallacyUseCase = analyzeFallacyUseCase,
        super(AnalyzerInitial()) {
    on<AnalyzeTextEvent>(_onAnalyzeText);
    on<ResetAnalyzerEvent>(_onReset);
  }

  /// จัดการ event AnalyzeTextEvent
  Future<void> _onAnalyzeText(
    AnalyzeTextEvent event,
    Emitter<AnalyzerState> emit,
  ) async {
    print('เริ่มวิเคราะห์ข้อความ: ${event.text.substring(0, event.text.length > 50 ? 50 : event.text.length)}...');

    // แสดง state loading
    emit(AnalyzerLoading());

    // เรียก UseCase
    final result = await _analyzeFallacyUseCase(
      AnalyzeFallacyParams(text: event.text),
    );

    // จัดการผลลัพธ์
    result.fold(
      (failure) {
        print('วิเคราะห์ล้มเหลว: ${failure.message}');
        emit(AnalyzerError(failure.message, failure: failure));
      },
      (entity) {
        print('วิเคราะห์สำเร็จ: ${entity.fallacyType.thaiName}');
        emit(AnalyzerSuccess(entity));
      },
    );
  }

  /// จัดการ event ResetAnalyzerEvent
  void _onReset(
    ResetAnalyzerEvent event,
    Emitter<AnalyzerState> emit,
  ) {
    print('รีเซ็ต AnalyzerBloc');
    emit(AnalyzerInitial());
  }
}