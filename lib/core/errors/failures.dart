// ไฟล์: failures.dart
// คำอธิบาย: กำหนด Failure classes สำหรับใช้กับ dartz Either
// ผู้เขียน: Logical Fallacy Detector Team

import 'package:equatable/equatable.dart';

/// คลาสฐานสำหรับ Failure ทั้งหมด
abstract class Failure extends Equatable {
  /// ข้อความแสดงความผิดพลาด
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Failure สำหรับข้อผิดพลาดจาก Server
class ServerFailure extends Failure {
  const ServerFailure(super.message);

  @override
  String toString() => 'ServerFailure: $message';
}

/// Failure สำหรับข้อผิดพลาดจาก Network
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);

  @override
  String toString() => 'NetworkFailure: $message';
}

/// Failure สำหรับข้อผิดพลาดจาก Cache
class CacheFailure extends Failure {
  const CacheFailure(super.message);

  @override
  String toString() => 'CacheFailure: $message';
}

/// Failure สำหรับข้อผิดพลาดจาก Database
class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);

  @override
  String toString() => 'DatabaseFailure: $message';
}

/// Failure สำหรับข้อผิดพลาดจากการแปลงข้อมูล
class ParsingFailure extends Failure {
  const ParsingFailure(super.message);

  @override
  String toString() => 'ParsingFailure: $message';
}

/// Failure สำหรับข้อผิดพลาดจากการ validate ข้อมูล
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);

  @override
  String toString() => 'ValidationFailure: $message';
}

/// Failure สำหรับข้อผิดพลาดจาก AI/ML
class AIFailure extends Failure {
  const AIFailure(super.message);

  @override
  String toString() => 'AIFailure: $message';
}

/// Failure สำหรับข้อผิดพลาดที่ไม่ทราบสาเหตุ
class UnknownFailure extends Failure {
  const UnknownFailure(super.message);

  @override
  String toString() => 'UnknownFailure: $message';
}

/// Failure สำหรับข้อมูลไม่พบในแคช
class CacheNotFoundFailure extends Failure {
  const CacheNotFoundFailure() : super('ไม่พบข้อมูลในแคช');

  @override
  String toString() => 'CacheNotFoundFailure: $message';
}