import 'dart:convert';
import 'package:http/http.dart' as http;
import 'authservice.dart';

class DonationService {
  static const String _baseUrl = 'http://192.168.0.145:8080/categorias-doacoes';

  // Buscar doação por ID
  static Future<Map<String, dynamic>?> getDonationById(int id) async {
    try {
      final token = await AuthService.getToken();

      final response = await http.get(
        Uri.parse('$_baseUrl/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'Erro ao buscar doação. Código: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Erro na requisição: $e');
    }
  }

  // Criar nova doação
  static Future<http.Response> createDonation(
    Map<String, dynamic> donation,
  ) async {
    try {
      final token = await AuthService.getToken();
      final response = await http.post(
        Uri.parse(_baseUrl),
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
