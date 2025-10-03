import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:app_doapego/services/authservice.dart';
import '../config.dart';

class AccountService {
  static Future<bool> deactivateAccount() async {
    try {
      final userId = await AuthService.getUserId();
      final token = await AuthService.getToken();
      
      if (userId == null || token == null) {
        return false;
      }
      
      final response = await http.patch(
        Uri.parse('$baseUrl/usuarios/$userId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'ativo': false}),
      );
      
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}