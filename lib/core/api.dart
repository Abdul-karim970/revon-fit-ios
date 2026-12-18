import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config.dart';

typedef Json = Map<String, dynamic>;

/// A failure the screens can explain. `message` comes from the server in the user's language,
/// or is empty for problems on the way there (code offline, timeout or blocked).
class ApiException implements Exception {
  const ApiException(this.code, [this.message = '', this.fields = const {}]);

  final String code;
  final String message;
  final Json fields;

  String? field(String name) {
    final value = fields[name];
    if (value is String) return value;
    if (value is List && value.isNotEmpty && value.first is String) return value.first as String;
    return null;
  }

  @override
  String toString() => 'ApiException($code, $message)';
}

class ApiResult {
  const ApiResult(this.data, this.meta, this.message);

  final dynamic data;
  final Json meta;
  final String message;

  Json get map => data is Json ? data as Json : throw const ApiException('invalid_response');
  List<Json> get list {
    if (data is! List || (data as List).any((item) => item is! Json)) {
      throw const ApiException('invalid_response');
    }
    return (data as List).cast<Json>();
  }
  int get lastPage {
    final pagination = meta['pagination'];
    final page = pagination is Json ? pagination['last_page'] : null;
    return page is int && page > 0 ? page : 1;
  }
}

class Api {
  Api({required this.token, required this.language, http.Client? client}) : _client = client ?? http.Client();

  /// Returns the current Firebase ID token. `refresh` asks Firebase for a new one.
  final Future<String?> Function({bool refresh}) token;
  final String Function() language;
  final http.Client _client;

  /// Called when the server says this account may not be used any more.
  void Function(ApiException)? onRejected;

  Future<ApiResult> get(String path, [Map<String, Object?> query = const {}]) => _send('GET', path, query: query);
  Future<ApiResult> post(String path, [Json body = const {}, Duration timeout = _timeout]) =>
      _send('POST', path, body: body, timeout: timeout);
  Future<ApiResult> put(String path, [Json body = const {}]) => _send('PUT', path, body: body);
  Future<ApiResult> delete(String path, [Json body = const {}]) => _send('DELETE', path, body: body);
  Future<ApiResult> upload(String path, String field, File file) => _send('POST', path, file: (field, file));

  static const _timeout = Duration(seconds: 25);

  Future<ApiResult> _send(
    String method,
    String path, {
    Map<String, Object?> query = const {},
    Json? body,
    (String, File)? file,
    Duration timeout = _timeout,
    bool retried = false,
  }) async {
    final base = Uri.tryParse(apiBase);
    final relative = Uri.tryParse(path);
    if (base == null || base.scheme != 'https' || base.host.isEmpty || base.userInfo.isNotEmpty ||
        (kReleaseMode && base.host != 'revon.fit') ||
        base.path != '/api/v1' || base.hasQuery || base.hasFragment ||
        relative == null || relative.hasScheme || relative.hasAuthority || relative.hasQuery || relative.hasFragment ||
        path.startsWith('/') || path.split('/').any((part) => part == '.' || part == '..' || part.isEmpty) ||
        relative.pathSegments.any((part) => part == '.' || part == '..' || part.contains('/'))) {
      throw const ApiException('invalid_request');
    }
    final cleaned = {
      for (final e in query.entries)
        if (e.value != null && e.value != '') e.key: '${e.value}',
    };
    final uri = base.replace(
      pathSegments: [...base.pathSegments, ...relative.pathSegments],
      queryParameters: cleaned.isEmpty ? null : cleaned,
    );
    final http.BaseRequest request;
    if (file != null) {
      request = http.MultipartRequest(method, uri)..files.add(await http.MultipartFile.fromPath(file.$1, file.$2.path));
    } else {
      request = http.Request(method, uri);
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        (request as http.Request).body = jsonEncode(body);
      }
    }
    request.followRedirects = false;

    final http.Response response;
    try {
      final idToken = await token(refresh: retried);
      request.headers.addAll({
        'Accept': 'application/json',
        'Accept-Language': language(),
        if (idToken != null) 'Authorization': 'Bearer $idToken',
      });
      response = await http.Response.fromStream(await _client.send(request).timeout(timeout)).timeout(timeout);
    } on TimeoutException {
      throw const ApiException('timeout');
    } on SocketException {
      throw const ApiException('offline');
    } on http.ClientException {
      throw const ApiException('offline');
    } on HandshakeException {
      throw const ApiException('offline');
    }

    final Json json;
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Json) throw const FormatException('Expected JSON object');
      json = decoded;
    } catch (_) {
      // The hosting company's bot protection answers with a web page instead of JSON.
      throw const ApiException('blocked');
    }
    if (json['success'] == true) {
      final meta = json['meta'];
      return ApiResult(json['data'], meta is Json ? meta : const {}, json['message'] is String ? json['message'] as String : '');
    }

    final error = ApiException(
      json['code'] is String ? json['code'] as String : 'server_error',
      json['message'] is String ? json['message'] as String : '',
      json['errors'] is Json ? json['errors'] as Json : const {},
    );
    if (error.code == 'token_expired' && !retried) {
      return _send(method, path, query: query, body: body, file: file, timeout: timeout, retried: true);
    }
    if (error.code case 'account_disabled' || 'unauthenticated' || 'token_expired') onRejected?.call(error);
    throw error;
  }
}
