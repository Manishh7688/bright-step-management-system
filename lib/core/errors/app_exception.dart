class AppException implements Exception {
  final String message;
  final int? statusCode;
  final String? code;
  final dynamic details;

  const AppException({
    required this.message,
    this.statusCode,
    this.code,
    this.details,
  });

  factory AppException.network([String? message]) => AppException(
        message: message ?? 'Network connection error. Please check your internet.',
        code: 'NETWORK_ERROR',
      );

  factory AppException.unauthorized([String? message]) => AppException(
        message: message ?? 'Your session has expired. Please sign in again.',
        statusCode: 401,
        code: 'UNAUTHORIZED',
      );

  factory AppException.forbidden([String? message]) => AppException(
        message: message ?? 'You do not have permission to perform this action.',
        statusCode: 403,
        code: 'FORBIDDEN',
      );

  factory AppException.notFound([String? message]) => AppException(
        message: message ?? 'The requested record was not found.',
        statusCode: 404,
        code: 'NOT_FOUND',
      );

  factory AppException.validation(String message, {dynamic details}) => AppException(
        message: message,
        statusCode: 422,
        code: 'VALIDATION_ERROR',
        details: details,
      );

  @override
  String toString() => 'AppException($code, $statusCode): $message';
}
