import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_api_service.dart';

const _tokenKey = 'employee_login_token';
const _userKey = 'employee_login_user';

class AuthProvider with ChangeNotifier {
  String? _token;
  Map<String, dynamic>? _user;

  String? get token => _token;
  Map<String, dynamic>? get user => _user;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;
  bool get isAdmin => _user?['role'] == 'admin';

  String? get userEmail => _user?['email']?.toString();
  String? get userName => _user?['name']?.toString();

  static Future<AuthProvider> create() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    final userJson = prefs.getString(_userKey);
    Map<String, dynamic>? user;
    if (userJson != null && userJson.isNotEmpty) {
      try {
        user = Map<String, dynamic>.from(jsonDecode(userJson) as Map);
      } catch (_) {
        user = null;
      }
    }
    final p = AuthProvider._(token: token, user: user);
    return p;
  }

  AuthProvider._({String? token, Map<String, dynamic>? user})
      : _token = token,
        _user = user;

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    if (_token != null) {
      await prefs.setString(_tokenKey, _token!);
    } else {
      await prefs.remove(_tokenKey);
    }
    if (_user != null) {
      await prefs.setString(_userKey, jsonEncode(_user));
    } else {
      await prefs.remove(_userKey);
    }
  }

  Future<void> login(String email, String password) async {
    final data = await AuthApiService.login(email, password);
    _token = data['token']?.toString();
    final u = data['user'];
    _user = u is Map ? Map<String, dynamic>.from(u) : null;
    await _save();
    notifyListeners();
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    String role = 'user',
  }) async {
    final data = await AuthApiService.register(
      name: name,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
      role: role,
    );
    _token = data['token']?.toString();
    final u = data['user'];
    _user = u is Map ? Map<String, dynamic>.from(u) : null;
    await _save();
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    await _save();
    notifyListeners();
  }
}
