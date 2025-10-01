import 'dart:convert';
import '../config.dart';
import '../utils/enums.dart';
import '../utils/unformat.dart';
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

      // DESFORMATAR telefone antes de enviar
      if (donation['telefoneContato'] != null) {
        donation['telefoneContato'] = removePhoneFormat(
          donation['telefoneContato'],
        );
      }

      // Garantir que status seja ANALISE (conforme especificação do backend)
      donation['status'] = "ANALISE";

      // Ajustar data para enviar só a parte da data (yyyy-MM-dd)
      if (donation['dataDoacao'] != null) {
        final data = DateTime.parse(donation['dataDoacao'].toString());
        donation['dataDoacao'] =
            "${data.year.toString().padLeft(4, '0')}-${data.month.toString().padLeft(2, '0')}-${data.day.toString().padLeft(2, '0')}";
      }

      final response = await http.post(
        Uri.parse('$baseUrl/doacoes'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(donation),
      );

      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception('Erro ao criar doação. Código: ${response.statusCode}');
      }

      return response;
    } catch (e) {
      throw Exception('Erro na requisição: $e');
    }
  }
}
