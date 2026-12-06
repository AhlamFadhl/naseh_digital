import 'package:equatable/equatable.dart';

/// Typed, UI-friendly description of what went wrong.
sealed class AppFailure extends Equatable {
  const AppFailure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class NetworkFailure extends AppFailure {
  const NetworkFailure([super.message = 'تأكد من اتصالك بالإنترنت']);
}

class TimeoutFailure extends AppFailure {
  const TimeoutFailure([super.message = 'انتهت مهلة الاتصال بالخادم']);
}

class ServerFailure extends AppFailure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure([super.message = 'انتهت صلاحية الجلسة']);
}

class AccountSuspendedFailure extends AppFailure {
  const AccountSuspendedFailure([
    super.message = 'هذا الحساب موقف الرجاء التواصل مع إدارة التطبيق',
  ]);
}

class ValidationFailure extends AppFailure {
  const ValidationFailure(super.message);
}

class CancelledFailure extends AppFailure {
  const CancelledFailure([super.message = 'تم إلغاء العملية']);
}

class CacheFailure extends AppFailure {
  const CacheFailure([super.message = 'تعذر الوصول إلى البيانات المحلية']);
}

class UnknownFailure extends AppFailure {
  const UnknownFailure([super.message = 'حدث خطأ غير متوقع']);
}
