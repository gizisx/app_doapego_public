import 'dart:convert';
import 'package:http/http.dart' as http;

class ValidationService {
  // Validar CPF usando API externa
  static Future<bool> validarCpf(String cpf) async {
    try {
      final cpfLimpo = cpf.replaceAll(RegExp(r'[^0-9]'), '');
      
      final response = await http.get(
        Uri.parse('https://api.cpfcnpj.com.br/$cpfLimpo/1'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['valid'] == true;
      }
      return false;
    } catch (e) {
      // Se API falhar, usa validação local
      return _validarCpfLocal(cpf);
    }
  }

  // Buscar endereço por CEP
  static Future<Map<String, String>?> buscarCep(String cep) async {
    try {
      final cepLimpo = cep.replaceAll(RegExp(r'[^0-9]'), '');
      
      final response = await http.get(
        Uri.parse('https://viacep.com.br/ws/$cepLimpo/json/'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['erro'] != null) return null;
        
        return {
          'estado': data['uf'] ?? '',
          'cidade': data['localidade'] ?? '',
          'bairro': data['bairro'] ?? '',
          'logradouro': data['logradouro'] ?? '',
        };
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Validação local de CPF (fallback)
  static bool _validarCpfLocal(String cpf) {
    final digits = cpf.replaceAll(RegExp(r'[^0-9]'), '');
    
    if (digits.length != 11) return false;
    if (RegExp(r'^(\d)\1*$').hasMatch(digits)) return false;

    int soma = 0;
    for (int i = 0; i < 9; i++) {
      soma += int.parse(digits[i]) * (10 - i);
    }
    int resto = soma % 11;
    int dv1 = resto < 2 ? 0 : 11 - resto;

    soma = 0;
    for (int i = 0; i < 10; i++) {
      soma += int.parse(digits[i]) * (11 - i);
    }
    resto = soma % 11;
    int dv2 = resto < 2 ? 0 : 11 - resto;

    return int.parse(digits[9]) == dv1 && int.parse(digits[10]) == dv2;
  }
}