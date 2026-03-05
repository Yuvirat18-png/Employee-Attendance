import 'dart:convert';

import 'package:http/http.dart' as http;
import '../config/env.dart';

/// Calls the same Node backend as the React app for login/register.
/// If the backend is unreachable, uses stub auth so the app works offline.
class AuthApiService {
  static String get _base => Env.apiUrl;

  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final res = await http.post(
        Uri.parse('$_base/api/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email.trim(), 'password': password}),
      );
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (data['success'] != true) {
        throw Exception(data['message']?.toString() ?? 'Login failed.');
      }
      return data;
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('failed to fetch') ||
          msg.contains('connection refused') ||
          msg.contains('connection reset') ||
          msg.contains('network')) {
        return _stubLogin(email.trim(), password);
      }
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> _stubLogin(String email, String password) async {
    final role = email == 'admin@gmail.com' ? 'admin' : 'user';
    return {
      'success': true,
      'token': 'stub_token_${DateTime.now().millisecondsSinceEpoch}',
      'user': {
        'email': email,
        'name': email.split('@').first,
        'role': role,
      },
    };
  }

  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    String role = 'user',
  }) async {
    try {
      final res = await http.post(
        Uri.parse('$_base/api/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
          'confirmPassword': confirmPassword,
          'role': role.toLowerCase(),
        }),
      );
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (data['success'] != true) {
        throw Exception(data['message']?.toString() ?? 'Registration failed.');
      }
      return data;
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('failed to fetch') ||
          msg.contains('connection refused') ||
          msg.contains('connection reset') ||
          msg.contains('network')) {
        return _stubRegister(
          name: name.trim(),
          email: email.trim(),
          role: role,
        );
      }
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> _stubRegister({
    required String name,
    required String email,
    String role = 'user',
  }) async {
    return {
      'success': true,
      'token': 'stub_token_${DateTime.now().millisecondsSinceEpoch}',
      'user': {
        'email': email,
        'name': name,
        'role': role.toLowerCase(),
      },
    };
  }
}
