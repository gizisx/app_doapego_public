import 'dart:convert';
import 'package:http/http.dart' as http;

class CepTest {
  static Future<void> testarCep(String cep) async {
    try {
      final cepLimpo = cep.replaceAll(RegExp(r'[^0-9]'), '');
      print('CEP limpo: $cepLimpo');
      
      final response = await http.get(
        Uri.parse('https://viacep.com.br/ws/$cepLimpo/json/'),
      );
      
      print('Status: ${response.statusCode}');
      print('Response: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data['erro'] != null) {
          print('CEP não encontrado');
          return;
        }
        
        print('Dados encontrados:');
        print('Estado: ${data['uf']}');
        print('Cidade: ${data['localidade']}');
        print('Bairro: ${data['bairro']}');
        print('Logradouro: ${data['logradouro']}');
      }
    } catch (e) {
      print('Erro: $e');
    }
  }
}