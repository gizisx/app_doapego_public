import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:app_doapego/services/authservice.dart';

class DonationService {
  static const String _baseUrl = 'http://localhost:8080/doacoes';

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
}
