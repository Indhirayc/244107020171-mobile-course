import 'package:dio/dio.dart';

import '../features/auth/data/datasources/token_store.dart';
import '../features/auth/domain/repositories/auth_repository.dart';

const _authRetryKey = 'authRetry';
const _networkRetryCountKey = 'networkRetryCount';

class _CachedResponseEntry {
  _CachedResponseEntry({required this.response, required this.cachedAt});

  final Response<dynamic> response;
  final DateTime cachedAt;
}

/// Lightweight in-memory TTL cache for idempotent GET requests.
class _GetCacheInterceptor extends Interceptor {
  static const Duration ttl = Duration(seconds: 60);
  static const int maxEntries = 50;
  final Map<String, _CachedResponseEntry> _cache = {};

  String _cacheKey(RequestOptions options) => options.uri.toString();

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.method.toUpperCase() != 'GET') {
      _cache.clear();
      return handler.next(options);
    }

    if (options.extra['skipCache'] == true) {
      return handler.next(options);
    }

    final key = _cacheKey(options);
    final entry = _cache[key];
    if (entry != null && DateTime.now().difference(entry.cachedAt) < ttl) {
      return handler.resolve(entry.response);
    }

    _cache.remove(key);
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (response.requestOptions.method.toUpperCase() == 'GET' &&
        response.statusCode == 200) {
      if (_cache.length >= maxEntries) {
        _cache.remove(_cache.keys.first);
      }
      _cache[_cacheKey(response.requestOptions)] = _CachedResponseEntry(
        response: response,
        cachedAt: DateTime.now(),
      );
    }
    handler.next(response);
  }
}

Dio buildApiClient(
  TokenStore store,
  AuthRepository auth, {
  void Function()? onSessionExpired,
  HttpClientAdapter? httpClientAdapter,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://example-campus-api.test',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: const {'Accept-Encoding': 'gzip, deflate'},
    ),
  );

  if (httpClientAdapter != null) {
    dio.httpClientAdapter = httpClientAdapter;
  }

  Future<void> expireSession() async {
    await store.clear();
    onSessionExpired?.call();
  }

  dio.interceptors.add(_GetCacheInterceptor());

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final access = await store.readAccess();

        if (access != null && access.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $access';
        }

        handler.next(options);
      },
      onError: (error, handler) async {
        // Retry transient network timeouts/5xx up to 2 times for GET requests.
        final request = error.requestOptions;
        final isTransient =
            error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout ||
            error.type == DioExceptionType.connectionError ||
            (error.response?.statusCode != null &&
                error.response!.statusCode! >= 500);
        final retryCount = (request.extra[_networkRetryCountKey] as int?) ?? 0;

        if (isTransient &&
            request.method.toUpperCase() == 'GET' &&
            retryCount < 2) {
          request.extra[_networkRetryCountKey] = retryCount + 1;
          try {
            final retryResponse = await dio.fetch<dynamic>(request);
            return handler.resolve(retryResponse);
          } on DioException catch (retryErr) {
            return handler.next(retryErr);
          }
        }

        if (error.response?.statusCode != 401) {
          return handler.next(error);
        }

        if (request.extra[_authRetryKey] == true) {
          await expireSession();
          return handler.next(error);
        }

        final refresh = await store.readRefresh();

        if (refresh == null || refresh.isEmpty) {
          await expireSession();
          return handler.next(error);
        }

        final result = await auth.refresh(refresh);

        final renewed = result.access;

        if (result.failure != null || renewed == null || renewed.isEmpty) {
          await expireSession();
          return handler.next(error);
        }

        try {
          await store.save(access: renewed, refresh: refresh);
        } catch (_) {
          await expireSession();
          return handler.next(error);
        }

        request
          ..extra[_authRetryKey] = true
          ..headers['Authorization'] = 'Bearer $renewed';

        try {
          final retry = await dio.fetch<dynamic>(request);
          return handler.resolve(retry);
        } on DioException catch (retryError) {
          return handler.next(retryError);
        }
      },
    ),
  );

  return dio;
}
