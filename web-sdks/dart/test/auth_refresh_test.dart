import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart'
    show CancelToken, FormData, MultipartFile, Options;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:groupvan/src/auth/auth_manager.dart';
import 'package:groupvan/src/auth/auth_models.dart';
import 'package:groupvan/src/clients/base_client.dart';
import 'package:groupvan/src/core/exceptions.dart';
import 'package:groupvan/src/core/http_client.dart';
import 'package:groupvan/src/core/response.dart';

const rejectedToken = (401, {'title': 'Invalid access token'});

var _tokenCount = 0;

String accessToken({Duration ttl = const Duration(minutes: 10)}) {
  String encode(Object part) =>
      base64Url.encode(utf8.encode(jsonEncode(part))).replaceAll('=', '');
  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
  final claims = {
    'sub': '42',
    'iat': now,
    'exp': now + ttl.inSeconds,
    'jti': 'jti-${_tokenCount++}',
  };
  return '${encode({'alg': 'RS256'})}.${encode(claims)}.signature';
}

Map<String, dynamic> session(String token) => {
  'access_token': token,
  'expires_in': 600,
  'user': {
    'id': 42,
    'email': 'user@example.com',
    'name': 'User',
    'created_at': '2024-01-01T00:00:00Z',
    'roles': <String>[],
    'has_identifix_access': false,
  },
};

class _Api extends ApiClient {
  _Api(super.httpClient, super.authManager);
}

/// Counts requests and fails them all, without real I/O so timers can be faked.
class _OfflineClient extends GroupVanHttpClient {
  _OfflineClient()
    : super(
        const HttpClientConfig(
          baseUrl: 'http://offline',
          enableLogging: false,
          enableCaching: false,
        ),
      );

  int attempts = 0;

  @override
  Future<GroupVanResponse<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    T Function(dynamic)? decoder,
  }) async {
    attempts++;
    throw NetworkException('offline');
  }
}

typedef _Reply = (int, Map<String, dynamic>);

/// GroupVAN stand-in that records what it was sent.
class _Server {
  _Server(this._server) {
    _server.listen((request) async {
      final body = await utf8.decodeStream(request);
      requests.add((request.uri.path, request.headers, body));
      final (status, reply) = switch (request.uri.path) {
        '/auth/login' => (200, session(accessToken(ttl: loginTtl))),
        '/auth/refresh' => await onRefresh(),
        '/api' => onApi(request.headers.value('authorization')),
        _ => (200, <String, dynamic>{}),
      };
      request.response
        ..statusCode = status
        ..headers.contentType = ContentType.json
        ..write(jsonEncode(reply));
      await request.response.close();
    });
  }

  final HttpServer _server;
  final requests = <(String, HttpHeaders, String)>[];
  Duration loginTtl = const Duration(minutes: 10);
  FutureOr<_Reply> Function() onRefresh = () => (200, session(accessToken()));
  _Reply Function(String? authorization) onApi = (_) => (200, {});

  String get url => 'http://127.0.0.1:${_server.port}';
  int count(String path) => requests.where((r) => r.$1 == path).length;
  Future<void> close() => _server.close(force: true);
}

void main() {
  late _Server server;
  late AuthManager auth;
  late _Api api;

  setUp(() async {
    HttpOverrides.global = null;
    FlutterSecureStorage.setMockInitialValues({});
    server = _Server(await HttpServer.bind('127.0.0.1', 0));
    final http = GroupVanHttpClient(
      HttpClientConfig(
        baseUrl: server.url,
        maxRetries: 0,
        enableLogging: false,
        enableCaching: false,
      ),
    );
    auth = AuthManager(httpClient: http);
    api = _Api(http, auth);
  });

  tearDown(() async {
    auth.dispose();
    await server.close();
  });

  Future<void> login() =>
      auth.login(email: 'user@example.com', password: 'pw', clientId: 'app');

  group('failed refresh', () {
    test('keeps the session when the server is unavailable', () async {
      await login();
      final token = auth.accessToken;
      server.onRefresh = () => (503, <String, dynamic>{});

      await expectLater(auth.refreshToken(), throwsA(isA<HttpException>()));

      expect(auth.isAuthenticated, isTrue);
      expect(auth.accessToken, token);
    });

    test('keeps the session when the server is unreachable', () async {
      await login();
      await server.close();

      await expectLater(auth.refreshToken(), throwsA(isA<NetworkException>()));

      expect(auth.isAuthenticated, isTrue);
    });

    for (final status in [401, 403]) {
      test('ends the session when refused with $status', () async {
        await login();
        server.onRefresh = () => (status, {'title': 'Invalid refresh token'});

        await expectLater(
          auth.refreshToken(),
          throwsA(isA<AuthenticationException>()),
        );

        expect(auth.currentStatus.state, AuthState.expired);
      });
    }

    test('near expiry still lets the current token be used', () async {
      server.loginTtl = const Duration(seconds: 100);
      await login();
      server.onRefresh = () => (503, <String, dynamic>{});

      await api.get<dynamic>('/api');

      expect(server.count('/auth/refresh'), 1);
    });

    test('recovers on the next call once the token has expired', () async {
      server.loginTtl = const Duration(seconds: -5);
      await login();
      server.onRefresh = () => (503, <String, dynamic>{});
      await expectLater(
        api.get<dynamic>('/api'),
        throwsA(isA<HttpException>()),
      );
      expect(auth.isAuthenticated, isTrue);

      server.onRefresh = () => (200, session(accessToken()));
      await api.get<dynamic>('/api');

      expect(server.count('/api'), 1);
    });
  });

  group('rejected access token', () {
    /// Accept only tokens issued after the login.
    void rejectLoginToken() {
      final stale = 'Bearer ${auth.accessToken}';
      server.onApi = (authorization) =>
          authorization == stale ? rejectedToken : (200, {'ok': true});
    }

    test('is replaced and the request resent', () async {
      await login();
      rejectLoginToken();

      final response = await api.post<dynamic>('/api', data: {'qty': 2});

      expect(response.data, {'ok': true});
      final bodies = server.requests
          .where((r) => r.$1 == '/api')
          .map((r) => r.$3);
      expect(bodies, ['{"qty":2}', '{"qty":2}']);
    });

    test('is replaced for uploads too', () async {
      await login();
      rejectLoginToken();
      final file = MultipartFile.fromBytes([104, 105], filename: 'a.txt');

      await api.post<dynamic>('/api', data: FormData.fromMap({'file': file}));

      expect(server.requests.last.$3, contains('hi'));
    });

    test('is refreshed once for requests rejected together', () async {
      await login();
      rejectLoginToken();

      await Future.wait([for (var i = 0; i < 5; i++) api.get<dynamic>('/api')]);

      expect(server.count('/auth/refresh'), 1);
    });

    test('is retried only once', () async {
      await login();
      server.onApi = (_) => rejectedToken;

      await expectLater(
        api.get<dynamic>('/api'),
        throwsA(isA<AuthenticationException>()),
      );

      expect(server.count('/api'), 2);
      expect(server.count('/auth/refresh'), 1);
    });

    test('is not assumed when the user lacks a role', () async {
      await login();
      server.onApi = (_) => (401, {'title': 'User not authorized'});

      await expectLater(
        api.get<dynamic>('/api'),
        throwsA(isA<AuthenticationException>()),
      );

      expect(server.count('/auth/refresh'), 0);
    });
  });

  test('SSO logout names the app whose refresh token to revoke', () async {
    server.onRefresh = () => (401, {'title': 'Missing refresh token'});
    await auth.initialize('app');
    await login();

    await auth.ssoLogout();

    final (_, headers, _) = server.requests.last;
    expect(headers.value('gv-client-id'), 'app');
  });

  testWidgets('a failed refresh is retried in the background', (tester) async {
    final http = _OfflineClient();
    final offline = AuthManager(httpClient: http);
    await offline.setSession(accessToken: accessToken());

    await expectLater(offline.refreshToken(), throwsA(isA<NetworkException>()));
    expect(http.attempts, 1);

    await tester.pump(const Duration(seconds: 30));
    await tester.pump(const Duration(seconds: 30));
    expect(http.attempts, 3);
    expect(offline.isAuthenticated, isTrue);

    offline.dispose();
    await tester.pump(const Duration(minutes: 5));
    expect(http.attempts, 3);
  });
}
