// `tokenProvider` is intentionally public-facing while the field it
// populates is private - see the analogous note in auth_bloc.dart.
// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../error/exceptions.dart';

/// Signature for a function that returns the current access token, if any.
///
/// [DioClient] is constructed once, at app startup, before any user is
/// logged in - so it cannot simply take a token *value*. Instead it takes a
/// provider function it calls on every request, which is wired (in the DI
/// container) to the auth local data source. This keeps `core/network` free
/// of any dependency on the `auth` feature.
typedef TokenProvider = Future<String?> Function();

/// Thin, reusable wrapper around [Dio].
///
/// This is the *only* place in the app that imports `package:dio`.
/// Data sources call [get]/[post] and receive either decoded JSON or a
/// typed [AppException] - never a raw `DioException`.
class DioClient {
  DioClient({required TokenProvider tokenProvider, Dio? dio})
      : _tokenProvider = tokenProvider,
        _dio = dio ?? Dio() {
    _dio.options = BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _tokenProvider();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;
  final TokenProvider _tokenProvider;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<dynamic>(path, queryParameters: queryParameters);
      return _asJsonMap(response);
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on AppException {
      rethrow;
    } catch (e) {
      throw ParsingException('Failed to parse response from $path: $e');
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _dio.post<dynamic>(path, data: data);
      return _asJsonMap(response);
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on AppException {
      rethrow;
    } catch (e) {
      throw ParsingException('Failed to parse response from $path: $e');
    }
  }

  Map<String, dynamic> _asJsonMap(Response<dynamic> response) {
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw ParsingException(
      'Expected a JSON object from ${response.requestOptions.path} but got ${data.runtimeType}.',
    );
  }

  AppException _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException('The request timed out. Please try again.');
      case DioExceptionType.connectionError:
        return const NetworkException('Unable to reach the server. Please check your connection.');
      case DioExceptionType.badCertificate:
        return const NetworkException('A secure connection could not be established.');
      case DioExceptionType.cancel:
        return const UnknownException('The request was cancelled.');
      case DioExceptionType.badResponse:
        return _mapStatusCode(e);
      case DioExceptionType.unknown:
        if (e.error is SocketException) {
          return const NetworkException('Unable to reach the server. Please check your connection.');
        }
        if (e.error is FormatException) {
          return ParsingException('Received an unexpected response from the server: ${e.error}');
        }
        return UnknownException(e.message ?? 'An unexpected error occurred.');
      // ignore: no_default_cases
      default:
        // Covers newer DioExceptionType values (e.g. transformTimeout) added
        // in later Dio releases that don't map to a case above.
        return UnknownException(e.message ?? 'An unexpected error occurred.');
    }
  }

  AppException _mapStatusCode(DioException e) {
    final statusCode = e.response?.statusCode ?? 0;
    final message = _extractServerMessage(e.response?.data);

    if (statusCode == 400) return ValidationException(message ?? 'Invalid request.');
    if (statusCode == 401) return UnauthorizedException(message ?? 'Invalid username or password.');
    if (statusCode == 403) return ForbiddenException(message ?? 'You do not have permission to do that.');
    if (statusCode == 404) return NotFoundException(message ?? 'The requested item could not be found.');
    if (statusCode >= 500) return ServerException(message ?? 'Something went wrong on the server.');
    return UnknownException(message ?? 'An unexpected error occurred (HTTP $statusCode).');
  }

  String? _extractServerMessage(dynamic data) {
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    return null;
  }
}
