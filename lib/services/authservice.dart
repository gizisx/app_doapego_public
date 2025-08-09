import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _baseUrl = 'http://localhost:8080/auth/user/login';

  static Future<String?> loginUser(String email, String senha) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'senha': senha}),
      );

      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      switch (response.statusCode) {
        case 200:
          final token = response.body;
          await _saveToken(token);
          return null;
        case 401:
          return 'E‑mail ou senha incorretos.';
        case 403:
          return 'Sua conta está desativada. Entre em contato com um administrador.';
        case 500:
          return 'Erro interno no servidor. Tente novamente mais tarde.';
        default:
          return 'Erro inesperado. Código: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('Erro na requisição: $e');
      return 'Não foi possível conectar ao servidor. Verifique sua conexão.';
    }
  }

  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }
}
