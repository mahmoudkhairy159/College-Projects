import 'dart:convert';

import 'package:fe_sektak/models/car.dart';
import 'package:fe_sektak/models/user.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  static final _instance = SessionManager._();
  SessionManager._();
  factory SessionManager() => _instance;

  static const _storage = FlutterSecureStorage();
  static const _key = 'fesektak.session';
  User? _user;
  String? _token;
  String? get token => _token;
  void Function()? onExpired;

  Future<void> getSessionManager() async {
    // Pre-token sessions cannot establish identity. Remove their plaintext data.
    final legacy = await SharedPreferences.getInstance();
    if (legacy.containsKey('user')) await legacy.remove('user');
  }

  Future<void> loadSession() async {
    _user = null;
    _token = null;
    final raw = await _storage.read(key: _key);
    if (raw == null) return;
    try {
      final saved = jsonDecode(raw) as Map<String, dynamic>;
      final token = saved['token'] as String;
      final fields = List<String>.from(saved['user']);
      if (fields.length != 10 || token.isEmpty || fields.first.isEmpty) {
        throw const FormatException('Invalid session');
      }
      final car = jsonDecode(fields[8]) as List?;
      if (car != null && car.length != 4) throw const FormatException();
      _user = User(
        id: fields[0],
        nationalId: fields[1],
        name: fields[2],
        email: fields[3],
        phoneNumber: fields[4],
        rate: double.parse(fields[5]),
        numberOfServices: int.parse(fields[6]),
        totalReview: double.parse(fields[7]),
        car: car == null ? null : Car(car[0], car[1], car[2], car[3]),
        uPhoto: fields[9],
      );
      _token = token;
    } on FormatException {
      await logout();
    } on TypeError {
      await logout();
    }
  }

  Future<void> createSession(User user, {String? token}) async {
    final credential = token ?? _token;
    if (credential == null ||
        credential.isEmpty ||
        (token == null && user.id != _user?.id)) {
      throw StateError('Sign in before updating the session.');
    }
    await _storage.write(
      key: _key,
      value: jsonEncode({'token': credential, 'user': user.toList()}),
    );
    _user = user;
    _token = credential;
  }

  bool isLoggin() => _token != null && _user != null;
  User? getUser() => _user;

  Future<void> expire(String sentToken) async {
    if (_token != sentToken) return;
    await logout();
    onExpired?.call();
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    await _storage.delete(key: _key);
  }
}
