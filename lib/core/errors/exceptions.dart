// ไฟล์: exceptions.dart
// คำอธิบาย: กำหนด Exception classes สำหรับใช้ใน Data Layer
// ผู้เขียน: Logical Fallacy Detector Team

/// คลาสฐานสำหรับ Exception ทั้งหมดในแอป
abstract class AppException implements Exception {
  /// ข้อความแสดงความผิดพลาด
  final String message;

  const AppException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

/// Exception สำหรับข้อผิดพลาดจาก Server
class ServerException extends AppException {
  const ServerException(super.message);
}

/// Exception สำหรับข้อผิดพลาดจาก Network
class NetworkException extends AppException {
  const NetworkException(super.message);
}

/// Exception สำหรับข้อผิดพลาดจาก Cache
class CacheException extends AppException {
  const CacheException(super.message);
}

/// Exception สำหรับข้อผิดพลาดจาก Database
class DatabaseException extends AppException {
  const DatabaseException(super.message);
}

/// Exception สำหรับข้อผิดพลาดจากการแปลงข้อมูล
class ParsingException extends AppException {
  const ParsingException(super.message);
}

/// Exception สำหรับข้อผิดพลาดจาก AI/ML
class AIException extends AppException {
  const AIException(super.message);
}

/// Exception สำหรับข้อมูลไม่พบ
class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

/// Exception สำหรับการยกเลิกโดยผู้ใช้
class CancelledException extends AppException {
  const CancelledException() : super('การดำเนินการถูกยกเลิกโดยผู้ใช้');
}

/// Exception สำหรับ Timeout
class TimeoutException extends AppException {
  const TimeoutException() : super('การเชื่อมต่อใช้เวลานานเกินไป');
}

/// Exception สำหรับ Unauthorized
class UnauthorizedException extends AppException {
  const UnauthorizedException() : super('ไม่ได้รับอนุญาตให้เข้าถึง');
}