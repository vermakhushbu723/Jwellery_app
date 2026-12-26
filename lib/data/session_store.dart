import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_client.dart';

/// The signed-in user of one area. Vendor and admin logins are independent.
class SessionStore extends ChangeNotifier {
  SessionStore._(this._key);
  static final vendor = SessionStore._('session_vendor_v1');
  static final admin = SessionStore._('session_admin_v1');

  final String _key;
  Json? _data;
  bool _loaded = false;

  String? get token => _data?['token'] as String?;
  bool get signedIn => token != null;
  String get userName => _data?['user']?['name'] as String? ?? '';
  String get role => _data?['user']?['role'] as String? ?? '';
  String get businessName => _data?['vendor']?['businessName'] as String? ?? '';

  String get initials => userName
      .split(' ')
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0].toUpperCase())
      .join();

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) _data ??= jsonDecode(raw) as Json;
      notifyListeners();
    } catch (_) {
      // Storage unavailable: the user signs in again.
    }
  }

  /// Saves a login response: `{token, user, vendor}`. Missing parts are kept.
  Future<void> save(Json session) async {
    _loaded = true;
    _data = {...?_data, ...session};
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(_data));
    } catch (_) {}
  }

  Future<void> clear() async {
    _loaded = true;
    _data = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (_) {}
  }
}
