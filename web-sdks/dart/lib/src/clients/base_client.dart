/// Base API client shared by all GroupVAN domain clients.
library;

import 'package:dio/dio.dart';

import '../auth/auth_manager.dart';
import '../core/exceptions.dart';
import '../core/http_client.dart';
import '../core/response.dart';

/// Base API client with common functionality
abstract class ApiClient {
  final GroupVanHttpClient httpClient;
  final AuthManager authManager;

  const ApiClient(this.httpClient, this.authManager);

  /// Make an authenticated GET request
  Future<GroupVanResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? decoder,
    Options? options,
  }) async {
    return _authorized(
      options,
      (options) => httpClient.get<T>(
        path,
        queryParameters: queryParameters,
        decoder: decoder,
        options: options,
      ),
    );
  }

  /// Make an authenticated POST request
  Future<GroupVanResponse<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? decoder,
    Options? options,
  }) async {
    return _authorized(
      options,
      (options) => httpClient.post<T>(
        path,
        data: _resendable(data),
        queryParameters: queryParameters,
        decoder: decoder,
        options: options,
      ),
    );
  }

  /// Make an authenticated PATCH request
  Future<GroupVanResponse<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? decoder,
    Options? options,
  }) async {
    return _authorized(
      options,
      (options) => httpClient.patch<T>(
        path,
        data: _resendable(data),
        queryParameters: queryParameters,
        decoder: decoder,
        options: options,
      ),
    );
  }

  /// Make an authenticated PUT request
  Future<GroupVanResponse<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? decoder,
    Options? options,
  }) async {
    return _authorized(
      options,
      (options) => httpClient.put<T>(
        path,
        data: _resendable(data),
        queryParameters: queryParameters,
        decoder: decoder,
        options: options,
      ),
    );
  }

  /// Make an authenticated DELETE request
  Future<GroupVanResponse<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    T Function(dynamic)? decoder,
    Options? options,
  }) async {
    return _authorized(
      options,
      (options) => httpClient.delete<T>(
        path,
        data: _resendable(data),
        queryParameters: queryParameters,
        decoder: decoder,
        options: options,
      ),
    );
  }

  /// Send a request with a valid access token, refreshing first if it is about
  /// to expire. If the server rejects the token anyway, refresh and retry once.
  Future<GroupVanResponse<T>> _authorized<T>(
    Options? options,
    Future<GroupVanResponse<T>> Function(Options options) send,
  ) async {
    final token = await authManager.getValidAccessToken();
    try {
      return await send(_withToken(options, token));
    } on AuthenticationException catch (e) {
      if (!e.isRejectedAccessToken) rethrow;
      final newToken = await authManager.replaceRejectedToken(token);
      return await send(_withToken(options, newToken));
    }
  }

  /// Dio can send a [FormData] only once, so each attempt gets its own copy.
  dynamic _resendable(dynamic data) => data is FormData ? data.clone() : data;

  Options _withToken(Options? options, String token) => Options(
    headers: <String, dynamic>{
      'Authorization': 'Bearer $token',
      ...?options?.headers,
    },
    method: options?.method,
    sendTimeout: options?.sendTimeout,
    receiveTimeout: options?.receiveTimeout,
    extra: options?.extra,
    followRedirects: options?.followRedirects,
    maxRedirects: options?.maxRedirects,
    persistentConnection: options?.persistentConnection,
    requestEncoder: options?.requestEncoder,
    responseDecoder: options?.responseDecoder,
    responseType: options?.responseType,
    validateStatus: options?.validateStatus,
  );
}
