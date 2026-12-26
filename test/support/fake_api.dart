import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jewel_platform/data/api_client.dart';
import 'package:jewel_platform/data/session_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Real backend responses, recorded by `Jwellery_backend/test/fixtures.js`.
final Json _fixtures =
    jsonDecode(File('test/support/fixtures.json').readAsStringSync()) as Json;

/// A fresh copy of one recorded response.
Json fixture(String route) => jsonDecode(jsonEncode(_fixtures[route])) as Json;

Future<void> signInVendor() =>
    SessionStore.vendor.save(fixture('VENDOR SESSION'));
Future<void> signInAdmin() => SessionStore.admin.save(fixture('ADMIN SESSION'));

/// Every request of the current test, e.g. 'POST /vendor/billing'.
final requests = <String>[];

/// Answers API calls from the fixtures; [offline] simulates a dead server.
void useFakeApi({bool offline = false}) {
  SharedPreferences.setMockInitialValues({});
  requests.clear();
  final categories = fixture('GET /admin/categories')['items'] as List;

  api.client = MockClient((request) async {
    if (offline) throw http.ClientException('offline');
    final path = request.url.path.replaceFirst('/api', '');
    final route = '${request.method} $path';
    requests.add(route);
    final Json body = request.body.isEmpty ? {} : jsonDecode(request.body);
    http.Response reply(Object data, [int status = 200]) =>
        http.Response.bytes(utf8.encode(jsonEncode(data)), status);

    if (path.startsWith('/admin/') &&
        request.headers['authorization'] != 'Bearer admin-token') {
      return reply({'message': 'Please sign in'}, 401);
    }
    if (route == 'POST /auth/admin/login') {
      return body['password'] == 'right-password'
          ? reply(fixture('ADMIN SESSION'))
          : reply({'message': 'Invalid admin username or password'}, 401);
    }
    if (path.startsWith('/admin/categories/')) {
      final id = path.split('/').last;
      final at = categories.indexWhere((c) => c['id'] == id);
      if (request.method == 'DELETE') {
        categories.removeAt(at);
      } else {
        final index = body.remove('index') as int?;
        if (at == -1) {
          categories.insert(index ?? categories.length, body);
        } else {
          categories[at] = body;
        }
      }
      return reply({'items': categories});
    }
    final key = route.replaceFirst(RegExp(r'/[a-f0-9]{24}(?=/)'), '');
    return _fixtures.containsKey(key)
        ? reply(_fixtures[key] as Object)
        : reply({'message': 'No fixture for $route'}, 404);
  });
}
