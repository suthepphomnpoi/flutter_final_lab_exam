// ไฟล์: scanner_bloc.dart
// คำอธิบาย: BLoC สำหรับการสแกนข้อความจากภาพ
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

// ==================== Events ====================

/// Base Event สำหรับ ScannerBloc
abstract class ScannerEvent extends Equatable {
  const ScannerEvent();

  @override
  List<Object?> get props => [];
}

/// Event สำหรับเลือกภาพจากแกลเลอรี่
class PickImageFromGalleryEvent extends ScannerEvent {}

/// Event สำหรับถ่ายภาพจากกล้อง
class CaptureImageFromCameraEvent extends ScannerEvent {}

/// Event สำหรับสแกนข้อความจากภาพ
class ScanTextFromImageEvent extends ScannerEvent {
  final String imagePath;

  const ScanTextFromImageEvent(this.imagePath);

  @override
  List<Object?> get props => [imagePath];
}

/// Event สำหรับรีเซ็ตสถานะ
class ResetScannerEvent extends ScannerEvent {}

// ==================== States ====================

/// Base State สำหรับ ScannerBloc
abstract class ScannerState extends Equatable {
  const ScannerState();

  @override
  List<Object?> get props => [];
}

/// State เริ่มต้น
class ScannerInitial extends ScannerState {}

/// State กำลังเลือกภาพ
class ScannerPickingImage extends ScannerState {}

/// State กำลังสแกน
class ScannerScanning extends ScannerState {
  final String? imagePath;

  const ScannerScanning({this.imagePath});

  @override
  List<Object?> get props => [imagePath];
}

/// State สแกนสำเร็จ
class ScannerSuccess extends ScannerState {
  final String extractedText;
  final String? imagePath;

  const ScannerSuccess({
    required this.extractedText,
    this.imagePath,
  });

  @override
  List<Object?> get props => [extractedText, imagePath];
}

/// State เกิดข้อผิดพลาด
class ScannerError extends ScannerState {
  final String message;

  const ScannerError(this.message);

  @override
  List<Object?> get props => [message];
}

// ==================== BLoC ====================

/// BLoC สำหรับจัดการการสแกนข้อความจากภาพ
class ScannerBloc extends Bloc<ScannerEvent, ScannerState> {
  final ImagePicker _imagePicker;
  final TextRecognizer _textRecognizer;

  ScannerBloc({
    ImagePicker? imagePicker,
    TextRecognizer? textRecognizer,
  })  : _imagePicker = imagePicker ?? ImagePicker(),
        _textRecognizer = textRecognizer ?? TextRecognizer(),
        super(ScannerInitial()) {
    on<PickImageFromGalleryEvent>(_onPickImageFromGallery);
    on<CaptureImageFromCameraEvent>(_onCaptureImageFromCamera);
    on<ScanTextFromImageEvent>(_onScanTextFromImage);
    on<ResetScannerEvent>(_onReset);
  }

  /// จัดการ event PickImageFromGalleryEvent
  Future<void> _onPickImageFromGallery(
    PickImageFromGalleryEvent event,
    Emitter<ScannerState> emit,
  ) async {
    print('เลือกภาพจากแกลเลอรี่');
    emit(ScannerPickingImage());

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image == null) {
        print('ผู้ใช้ยกเลิกการเลือกภาพ');
        emit(ScannerInitial());
        return;
      }

      print('เลือกภาพสำเร็จ: ${image.path}');
      add(ScanTextFromImageEvent(image.path));
    } catch (e) {
      print('เกิดข้อผิดพลาดในการเลือกภาพ: $e');
      emit(ScannerError('ไม่สามารถเลือกภาพได้: $e'));
    }
  }

  /// จัดการ event CaptureImageFromCameraEvent
  Future<void> _onCaptureImageFromCamera(
    CaptureImageFromCameraEvent event,
    Emitter<ScannerState> emit,
  ) async {
    print('ถ่ายภาพจากกล้อง');
    emit(ScannerPickingImage());

    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (image == null) {
        print('ผู้ใช้ยกเลิกการถ่ายภาพ');
        emit(ScannerInitial());
        return;
      }

      print('ถ่ายภาพสำเร็จ: ${image.path}');
      add(ScanTextFromImageEvent(image.path));
    } catch (e) {
      print('เกิดข้อผิดพลาดในการถ่ายภาพ: $e');
      emit(ScannerError('ไม่สามารถถ่ายภาพได้: $e'));
    }
  }

  /// จัดการ event ScanTextFromImageEvent
  Future<void> _onScanTextFromImage(
    ScanTextFromImageEvent event,
    Emitter<ScannerState> emit,
  ) async {
    print('เริ่มสแกนข้อความจากภาพ: ${event.imagePath}');
    emit(ScannerScanning(imagePath: event.imagePath));

    try {
      // สร้าง InputImage จาก path
      final inputImage = InputImage.fromFilePath(event.imagePath);

      // สแกนข้อความ
      final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);

      // รวมข้อความทั้งหมด
      final String extractedText = recognizedText.text;

      if (extractedText.trim().isEmpty) {
        print('ไม่พบข้อความในภาพ');
        emit(const ScannerError('ไม่พบข้อความในภาพ กรุณาเลือกภาพอื่น'));
        return;
      }

      print('สแกนสำเร็จ พบข้อความ ${extractedText.length} ตัวอักษร');
      emit(ScannerSuccess(
        extractedText: extractedText,
        imagePath: event.imagePath,
      ));
    } catch (e) {
      print('เกิดข้อผิดพลาดในการสแกน: $e');
      emit(ScannerError('ไม่สามารถสแกนข้อความได้: $e'));
    }
  }

  /// จัดการ event ResetScannerEvent
  void _onReset(
    ResetScannerEvent event,
    Emitter<ScannerState> emit,
  ) {
    print('รีเซ็ต ScannerBloc');
    emit(ScannerInitial());
  }

  @override
  Future<void> close() {
    _textRecognizer.close();
    return super.close();
  }
}