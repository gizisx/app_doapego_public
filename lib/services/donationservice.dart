import 'dart:convert';
import '../config.dart';

import 'package:http/http.dart' as http;
import 'authservice.dart';

class DonationService {
  // Buscar doação por ID
  static Future<Map<String, dynamic>> getDonationById(int id) async {
    final token = await AuthService.getToken();

    final response = await http.get(
      Uri.parse('$baseUrl/doacoes/$id'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      // Decodificando os bytes corretamente
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return data as Map<String, dynamic>;
    } else {
      throw Exception(
        'Erro ao buscar doação: ${response.statusCode} - ${response.body}',
      );
    }
  }

  // Novo método: buscar doações de um usuário
  static Future<List<Map<String, dynamic>>> getDoacoesPorUsuario(
    int userId,
  ) async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/doacoes/usuario/$userId'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return List<Map<String, dynamic>>.from(data['items']);
    } else {
      throw Exception('Erro ao buscar doações');
    }
  }

  // Criar nova doação
  static Future<http.Response> createDonation(
    Map<String, dynamic> donation,
  ) async {
    try {
      final token = await AuthService.getToken();
      final response = await http.post(
        Uri.parse('$baseUrl/doacoes'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(donation),
      );

      // DEBUG
      print("Status: ${response.statusCode}");
      print("Body: ${response.body}");

      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception('Erro ao criar doação. Código: ${response.statusCode}');
      }

      // ⚠️ Retorna o response para poder acessar statusCode e body
      return response;
    } catch (e) {
      print("Erro na requisição: $e");
      throw Exception('Erro na requisição: $e');
    }
  }
}
