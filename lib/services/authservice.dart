import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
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

      if (response.statusCode == 200) {
        final token = response.body; // token puro do backend
        await _saveToken(token);

        // Decodifica o token para pegar o id
        final decoded = JwtDecoder.decode(token);
        final userId = decoded['id']; // pega o id do payload
        await _saveUserId(userId);

        return null;
      } else if (response.statusCode == 401) {
        return 'E‑mail ou senha incorretos.';
      } else if (response.statusCode == 403) {
        return 'Sua conta está desativada.';
      } else {
        return 'Erro inesperado. Código: ${response.statusCode}';
      }
    } catch (e) {
      debugPrint('Erro na requisição: $e');
      return 'Não foi possível conectar ao servidor.';
    }
  }

  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  static Future<void> _saveUserId(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('userId', userId);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('userId');
  }
}
