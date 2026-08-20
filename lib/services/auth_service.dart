import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/user.dart';

class AuthService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  String? _accessToken;

  String? get accessToken => _accessToken;

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'email': email.trim(),
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      return true;
    }

    if (response.statusCode == 400) {
      final data = jsonDecode(response.body);
      throw Exception(data['detail'] ?? 'Registration failed');
    }

    throw Exception(
      'Registration failed: ${response.statusCode}',
    );
  }

  Future<User?> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      _accessToken = data['access_token'];

      final userData = data['user'];

      return User(
        name: userData['name'],
        email: userData['email'],
      );
    }

    if (response.statusCode == 401) {
      return null;
    }

    throw Exception(
      'Login failed: ${response.statusCode} ${response.body}',
    );
  }
}