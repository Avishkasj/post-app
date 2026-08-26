import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posts_app/core/error/exceptions.dart';
import 'package:posts_app/core/network/dio_client.dart';

/// A [HttpClientAdapter] that never touches the real network: it records
/// the [RequestOptions] it was asked to send and returns a canned
/// response. This lets these tests assert on the exact HTTP method,
/// path, query parameters, and headers Dio was told to send, without any
/// external HTTP mocking package.
class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? lastRequest;
  Object? responseBody = <String, dynamic>{};
  int statusCode = 200;
  String? rawBody;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    final bytes = utf8.encode(rawBody ?? jsonEncode(responseBody));
    return ResponseBody.fromBytes(
      bytes,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

void main() {
  late _RecordingAdapter adapter;
  late Dio dio;

  setUp(() {
    adapter = _RecordingAdapter();
    dio = Dio()..httpClientAdapter = adapter;
  });

  group('request construction', () {
    test('get_sendsCorrectMethodPathAndQueryParameters', () async {
      final client = DioClient(tokenProvider: () async => null, dio: dio);
      adapter.responseBody = {'posts': [], 'total': 0, 'skip': 0, 'limit': 10};

      await client.get('/posts', queryParameters: {'limit': 10, 'skip': 0});

      expect(adapter.lastRequest!.method, 'GET');
      expect(adapter.lastRequest!.path, '/posts');
      expect(adapter.lastRequest!.queryParameters, {'limit': 10, 'skip': 0});
    });

    test('post_sendsCorrectMethodPathAndBody', () async {
      final client = DioClient(tokenProvider: () async => null, dio: dio);
      adapter.responseBody = {'id': 1, 'username': 'emilys', 'accessToken': 'tok'};

      await client.post('/auth/login', data: {'username': 'emilys', 'password': 'emilyspass'});

      expect(adapter.lastRequest!.method, 'POST');
      expect(adapter.lastRequest!.path, '/auth/login');
      expect(adapter.lastRequest!.data, {'username': 'emilys', 'password': 'emilyspass'});
    });

    test('request_withToken_attachesBearerAuthorizationHeader', () async {
      final client = DioClient(tokenProvider: () async => 'my-secret-token', dio: dio);
      adapter.responseBody = <String, dynamic>{};

      await client.get('/auth/me');

      expect(adapter.lastRequest!.headers['Authorization'], 'Bearer my-secret-token');
    });

    test('request_withoutToken_omitsAuthorizationHeader', () async {
      final client = DioClient(tokenProvider: () async => null, dio: dio);
      adapter.responseBody = <String, dynamic>{};

      await client.get('/posts');

      expect(adapter.lastRequest!.headers.containsKey('Authorization'), isFalse);
    });
  });

  group('response handling', () {
    test('get_withValidJsonObject_returnsDecodedMap', () async {
      final client = DioClient(tokenProvider: () async => null, dio: dio);
      adapter.responseBody = {'id': 5, 'title': 'Hello'};

      final result = await client.get('/posts/5');

      expect(result, {'id': 5, 'title': 'Hello'});
    });

    test('get_withMalformedJsonBody_throwsParsingException', () async {
      final client = DioClient(tokenProvider: () async => null, dio: dio);
      adapter.rawBody = 'this is not json {{{';

      expect(() => client.get('/posts'), throwsA(isA<ParsingException>()));
    });

    test('get_withNonObjectJsonResponse_throwsParsingException', () async {
      final client = DioClient(tokenProvider: () async => null, dio: dio);
      adapter.rawBody = '[1, 2, 3]';

      expect(() => client.get('/posts'), throwsA(isA<ParsingException>()));
    });
  });

  group('HTTP error mapping', () {
    test('get_on400_throwsValidationException', () async {
      final client = DioClient(tokenProvider: () async => null, dio: dio);
      adapter.statusCode = 400;
      adapter.responseBody = {'message': 'Invalid request'};

      expect(() => client.get('/posts'), throwsA(isA<ValidationException>()));
    });

    test('get_on401_throwsUnauthorizedException', () async {
      final client = DioClient(tokenProvider: () async => null, dio: dio);
      adapter.statusCode = 401;
      adapter.responseBody = {'message': 'Invalid credentials'};

      expect(() => client.get('/auth/me'), throwsA(isA<UnauthorizedException>()));
    });

    test('get_on403_throwsForbiddenException', () async {
      final client = DioClient(tokenProvider: () async => null, dio: dio);
      adapter.statusCode = 403;

      expect(() => client.get('/posts'), throwsA(isA<ForbiddenException>()));
    });

    test('get_on404_throwsNotFoundException', () async {
      final client = DioClient(tokenProvider: () async => null, dio: dio);
      adapter.statusCode = 404;

      expect(() => client.get('/posts/9999'), throwsA(isA<NotFoundException>()));
    });

    test('get_on500_throwsServerException', () async {
      final client = DioClient(tokenProvider: () async => null, dio: dio);
      adapter.statusCode = 500;

      expect(() => client.get('/posts'), throwsA(isA<ServerException>()));
    });

    test('get_on503_throwsServerException', () async {
      final client = DioClient(tokenProvider: () async => null, dio: dio);
      adapter.statusCode = 503;

      expect(() => client.get('/posts'), throwsA(isA<ServerException>()));
    });
  });
}
