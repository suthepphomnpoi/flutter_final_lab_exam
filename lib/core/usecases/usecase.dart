// ไฟล์: usecase.dart
// คำอธิบาย: กำหนด Base UseCase class สำหรับ Clean Architecture
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../errors/failures.dart';

/// คลาสฐานสำหรับ UseCase ทั้งหมด
/// Type คือประเภทของข้อมูลที่ return
/// Params คือประเภทของ parameters ที่ส่งเข้ามา
abstract class UseCase<Type, Params> {
  /// เรียกใช้ UseCase
  Future<Either<Failure, Type>> call(Params params);
}

/// คลาสสำหรับ UseCase ที่ไม่ต้องการ parameters
class NoParams extends Equatable {
  @override
  List<Object?> get props => [];
}