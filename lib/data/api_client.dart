import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'session_store.dart';

typedef Json = Map<String, dynamic>;

/// An API failure with a message that can be shown to the user.
class ApiException implements Exception {
  final int status; // 0 = server not reachable
  final String message;
  const ApiException(this.status, this.message);

  @override
  String toString() => message;
}

/// Backend address. Set it for real builds:
/// `flutter build web --dart-define=API_URL=https://api.example.com/api`
String get apiBaseUrl {
  const configured = String.fromEnvironment('API_URL');
  if (configured.isNotEmpty) return configured;
  // The Android emulator reaches the computer's localhost at 10.0.2.2.
  final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? '10.0.2.2'
      : 'localhost';
  return 'http://$host:5050/api';
}

/// JSON client for the backend. `/admin/...` calls use the admin login,
/// everything else the vendor login (when there is one).
class ApiClient {
  http.Client client = http.Client(); // replaced by tests

  Future<Json> get(String path) => _send('GET', path);
  Future<Json> post(String path, [Json body = const {}]) =>
      _send('POST', path, body);
  Future<Json> put(String path, Json body) => _send('PUT', path, body);
  Future<Json> patch(String path, Json body) => _send('PATCH', path, body);
  Future<Json> delete(String path) => _send('DELETE', path);

  Future<Json> _send(String method, String path, [Json? body]) async {
    final session = path.startsWith('/admin')
        ? SessionStore.admin
        : SessionStore.vendor;
    final token = path.startsWith('/public') ? null : session.token;

    final request = http.Request(method, Uri.parse('$apiBaseUrl$path'));
    if (token != null) request.headers['authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await client.send(request),
      ).timeout(const Duration(seconds: 25));
    } on TimeoutException {
      throw const ApiException(0, 'The server is taking too long. Try again.');
    } catch (_) {
      throw const ApiException(0, 'Cannot reach the server. Try again.');
    }

    Json data;
    try {
      data = jsonDecode(utf8.decode(response.bodyBytes)) as Json;
    } catch (_) {
      throw ApiException(response.statusCode, 'Unexpected server response.');
    }
    if (response.statusCode >= 400) {
      if (response.statusCode == 401 &&
          token != null &&
          token == session.token) {
        await session.clear();
      }
      throw ApiException(
        response.statusCode,
        data['message'] as String? ?? 'Something went wrong.',
      );
    }
    return data;
  }
}

final api = ApiClient();
