import 'dart:convert';
import '../config.dart';
import '../utils/unformat.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static Future<String?> loginUser(String email, String senha) async {
    try {
      // Email já vem limpo, senha também
      final response = await http.post(
        Uri.parse('$baseUrl/auth/user/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email.trim(), 'senha': senha}),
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
        return 'Sua conta está desativada.\nPara mais detalhes, entre em contato com o suporte.';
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

  static Future<String?> getUserEmail() async {
    final token = await getToken();
    if (token == null) return null;

    try {
      final decoded = JwtDecoder.decode(token);
      return decoded['email'] as String?;
    } catch (e) {
      return null;
    }
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    final userId = await getUserId();
    return token != null && userId != null;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('userId');
  }

  // Solicitar redefinição de senha
  static Future<String?> solicitarRedefinicaoSenha(String email) async {
    try {
      debugPrint('=== REDEFINIÇÃO SENHA DEBUG ===');
      debugPrint('URL: $baseUrl/redefinir-senha/solicitar');
      debugPrint('Email: $email');

      final response = await http.post(
        Uri.parse('$baseUrl/redefinir-senha/solicitar'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'tipoUsuario': 'USUARIO'}),
      );

      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');
      debugPrint('=== FIM DEBUG ===');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // NO CONTENT - como definido no backend
        return null; // Sucesso
      } else if (response.statusCode == 404) {
        return 'E-mail não encontrado.';
      } else {
        try {
          final errorData = jsonDecode(response.body);
          final detail =
              errorData['detail'] ??
              errorData['message'] ??
              'Erro ao solicitar redefinição.';
          return detail;
        } catch (e) {
          return 'Erro inesperado. Status: ${response.statusCode}';
        }
      }
    } catch (e) {
      debugPrint('Erro na requisição: $e');
      return 'Não foi possível conectar ao servidor.';
    }
  }

  // Confirmar redefinição de senha - CORRETO
  static Future<String?> confirmarRedefinicaoSenha(
    String email,
    String token,
    String novaSenha,
  ) async {
    try {
      debugPrint('=== CONFIRMAR REDEFINIÇÃO DEBUG ===');
      debugPrint('URL: $baseUrl/redefinir-senha/confirmar');
      debugPrint('Email: $email');
      debugPrint('Token: $token');

      final response = await http.post(
        Uri.parse('$baseUrl/redefinir-senha/confirmar'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'token': token,
          'novaSenha': novaSenha,
          'tipoUsuario': 'USUARIO',
        }),
      );

      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');
      debugPrint('=== FIM DEBUG ===');

      // ✅ VERIFICAÇÃO SIMPLES E DIRETA:
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return null; // ✅ SUCESSO - senha redefinida
      } else {
        // ❌ QUALQUER OUTRO STATUS (400, 500, etc.)
        return 'Código inválido ou expirado. Solicite um novo código.';
      }
    } catch (e) {
      debugPrint('Erro na requisição: $e');
      return 'Não foi possível conectar ao servidor. Verifique sua conexão.';
    }
  }

  // Cadastrar usuário - DESFORMATAR dados antes de enviar
  static Future<String?> registerUser(Map<String, dynamic> userData) async {
    try {
      print('=== CADASTRO DEBUG ===');
      print('URL: $baseUrl/usuarios');
      print('Dados enviados: ${jsonEncode(userData)}');

      final response = await http.post(
        Uri.parse(
          '$baseUrl/usuarios',
        ), // Usa $baseUrl do config.dart conforme orientação da chefe
        headers: {
          'Content-Type': 'application/json',
        }, // Header obrigatório para JSON
        body: jsonEncode(userData), // Converte Map para JSON
      );

      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');
      print('=== FIM DEBUG ===');

      if (response.statusCode == 201 || response.statusCode == 200) {
        return null; // Sucesso - retorna null quando dá certo
      } else if (response.statusCode == 400) {
        return 'Dados inválidos. Verifique as informações.'; // Erro de validação
      } else if (response.statusCode == 409) {
        return 'E-mail ou CPF já cadastrado.'; // Conflito - dados duplicados
      } else if (response.statusCode == 500) {
        // Verifica se é erro de dados duplicados
        try {
          final errorData = jsonDecode(response.body);
          final detail = errorData['detail'] ?? '';
          final title = errorData['title'] ?? '';

          // Se é "Erro de sistema" genérico, provavelmente é duplicação
          if (title.toLowerCase().contains('erro de sistema') ||
              detail.toLowerCase().contains('erro interno inesperado')) {
            return 'CPF ou e-mail já cadastrado. Verifique os dados.';
          }

          // Outras verificações específicas
          if (detail.toLowerCase().contains('cpf') ||
              detail.toLowerCase().contains('email') ||
              detail.toLowerCase().contains('duplicat') ||
              detail.toLowerCase().contains('já existe')) {
            return 'CPF ou e-mail já cadastrado. Verifique os dados.';
          }
        } catch (e) {
          // Se não conseguir decodificar, assume duplicação
          return 'CPF ou e-mail já cadastrado. Verifique os dados.';
        }

        return 'Erro interno do servidor. Tente novamente em alguns segundos.';
      } else {
        return 'Erro ao cadastrar usuário: ${response.statusCode}'; // Outros erros
      }
    } catch (e) {
      debugPrint('Erro na requisição: $e'); // Log de erro de conexão
      return 'Erro na conexão: $e'; // Erro de rede/conexão
    }
  }
}
