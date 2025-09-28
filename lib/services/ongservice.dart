import 'dart:convert';
import '../config.dart';
import 'package:http/http.dart' as http;
import 'authservice.dart';

class OngService {
  static Future<Map<String, dynamic>> getOngById(int id) async {
    final token = await AuthService.getToken();
    
    final response = await http.get(
      Uri.parse('$baseUrl/ongs/$id'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return data as Map<String, dynamic>;
    } else {
      throw Exception('Erro ao buscar ONG: ${response.statusCode}');
    }
  }

  static Future<Map<String, dynamic>?> getEnderecoOng(int ongId) async {
    final token = await AuthService.getToken();
    
    final response = await http.get(
      Uri.parse('$baseUrl/enderecos-ong'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final enderecos = List<Map<String, dynamic>>.from(data['items']);
      
      for (var endereco in enderecos) {
        if (endereco['ong']['id'] == ongId) {
          return endereco;
        }
      }
    }
    return null;
  }

  static Future<List<Map<String, dynamic>>> getAllOngs() async {
    final token = await AuthService.getToken();
    
    final response = await http.get(
      Uri.parse('$baseUrl/ongs'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      return List<Map<String, dynamic>>.from(data['items']);
    } else {
      throw Exception('Erro ao buscar ONGs: ${response.statusCode}');
    }
  }
}