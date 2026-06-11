class AppException implements Exception {
  const AppException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'AppException($statusCode): $message';

  // Factory constructor untuk error yang sering terjadi

  factory AppException.network() => const AppException(
        'No internet connection. Please check your network and try again.',
      );

  factory AppException.timeout() => const AppException(
        'The request timed out. Please try again.',
      );

  factory AppException.server(int statusCode, String message) =>
      AppException(message, statusCode: statusCode);

  factory AppException.unknown() => const AppException(
        'An unexpected error occurred. Please try again.',
      );
}
