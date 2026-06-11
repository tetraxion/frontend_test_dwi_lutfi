import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../error/app_exception.dart';

class DioClient {
  DioClient._() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(_AppInterceptor());
    _dio.interceptors.add(LogInterceptor(
      requestHeader: false,
      responseHeader: false,
      requestBody: true,
      responseBody: true,
    ));
  }

  static final DioClient _instance = DioClient._();

  static DioClient get instance => _instance;

  late final Dio _dio;

  Dio get dio => _dio;
}

class _AppInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppException appException;

    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        appException = AppException.timeout();
      case DioExceptionType.connectionError:
        appException = AppException.network();
      case DioExceptionType.badResponse:
        final statusCode = err.response?.statusCode ?? 0;
        final message = _extractMessage(err.response) ?? err.message ?? 'Server error';
        appException = AppException.server(statusCode, message);
      default:
        appException = AppException.unknown();
    }

    // Reject dengan custom exception AppException
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        error: appException,
        type: err.type,
        response: err.response,
      ),
    );
  }

  String? _extractMessage(Response<dynamic>? response) {
    try {
      final data = response?.data;
      if (data is Map<String, dynamic>) {
        return data['error'] as String?;
      }
    } catch (_) {}
    return null;
  }
}
