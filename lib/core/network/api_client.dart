import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/api_constants.dart';
import '../errors/app_exception.dart';

class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;

  const ApiResponse({
    required this.success,
    this.message,
    this.data,
  });
}

class PaginatedResponse<T> {
  final List<T> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const PaginatedResponse({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  bool get hasMore => currentPage < lastPage;
}

class TokenStorageService {
  final FlutterSecureStorage _storage;

  TokenStorageService([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  Future<void> saveToken(String token) async {
    try {
      await _storage.write(key: ApiConstants.accessTokenKey, value: token);
    } catch (_) {
      // Fallback safely in web/test environments if secure storage is unavailable.
    }
  }

  Future<String?> getToken() async {
    try {
      return await _storage.read(key: ApiConstants.accessTokenKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearTokens() async {
    try {
      await _storage.delete(key: ApiConstants.accessTokenKey);
      await _storage.delete(key: ApiConstants.refreshTokenKey);
    } catch (_) {}
  }
}

class ApiClient {
  final Dio _dio;
  final TokenStorageService _tokenStorage;

  ApiClient({Dio? dio, TokenStorageService? tokenStorage})
      : _tokenStorage = tokenStorage ?? TokenStorageService(),
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConstants.baseUrl,
                connectTimeout: ApiConstants.connectTimeout,
                receiveTimeout: ApiConstants.receiveTimeout,
                headers: const {
                  'Accept': 'application/json',
                  'Content-Type': 'application/json',
                },
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenStorage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;

  Future<Response<dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<Response<dynamic>> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.post(path, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<Response<dynamic>> put(
    String path, {
    dynamic data,
  }) async {
    try {
      return await _dio.put(path, data: data);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  Future<Response<dynamic>> delete(String path) async {
    try {
      return await _dio.delete(path);
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  AppException _mapDioError(DioException error) {
    final statusCode = error.response?.statusCode;
    final serverMessage = error.response?.data is Map<String, dynamic>
        ? (error.response?.data['message'] as String?)
        : null;

    if (statusCode == 401) return AppException.unauthorized(serverMessage);
    if (statusCode == 403) return AppException.forbidden(serverMessage);
    if (statusCode == 404) return AppException.notFound(serverMessage);
    if (statusCode == 422) {
      return AppException.validation(
        serverMessage ?? 'Validation failed.',
        details: error.response?.data,
      );
    }
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return AppException.network();
    }
    return AppException(
      message: serverMessage ?? error.message ?? 'Unexpected server error.',
      statusCode: statusCode,
    );
  }
}

final tokenStorageProvider = Provider<TokenStorageService>(
  (ref) => TokenStorageService(),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(tokenStorage: ref.watch(tokenStorageProvider)),
);
