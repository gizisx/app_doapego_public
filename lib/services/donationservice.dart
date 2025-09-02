import 'dart:convert';
import 'package:http/http.dart' as http;

class DonationService {
  final String baseUrl = "http://localhost:8080/doacoes";
  // Troque pelo IP/URL real do backend (ex: http://10.0.2.2:8080 se estiver no emulador Android)

  // Buscar uma doação pelo ID
  Future<Map<String, dynamic>?> getDonationById(int id) async {
    final response = await http.get(Uri.parse("$baseUrl/$id"));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print("Erro ao buscar doação: ${response.statusCode}");
      return null;
    }
  }

  // Listar doações com paginação e filtros
  Future<Map<String, dynamic>?> getDonations({
    int page = 1,
    String sortProperty = "id",
    String sortDirection = "desc",
    String? nome,
    String? dataDoacao,
    String? status,
    int? usuarioId,
    int? ongId,
    int? enderecoOngId,
    int? categoriaDoacaoId,
  }) async {
    final queryParams = {
      "page": page.toString(),
      "sortProperty": sortProperty,
      "sortDirection": sortDirection,
      if (nome != null) "nome": nome,
      if (dataDoacao != null) "dataDoacao": dataDoacao,
      if (status != null) "status": status,
      if (usuarioId != null) "usuarioId": usuarioId.toString(),
      if (ongId != null) "ongId": ongId.toString(),
      if (enderecoOngId != null) "enderecoOngId": enderecoOngId.toString(),
      if (categoriaDoacaoId != null)
        "categoriaDoacaoId": categoriaDoacaoId.toString(),
    };

    final uri = Uri.parse(baseUrl).replace(queryParameters: queryParams);

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print("Erro ao listar doações: ${response.statusCode}");
      return null;
    }
  }

  // Criar uma nova doação
  Future<Map<String, dynamic>?> createDonation(
    Map<String, dynamic> donationData,
  ) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(donationData),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      print("Erro ao criar doação: ${response.statusCode}");
      return null;
    }
  }

  // Atualizar uma doação (PUT - substitui tudo)
  Future<Map<String, dynamic>?> updateDonation(
    int id,
    Map<String, dynamic> donationData,
  ) async {
    final response = await http.put(
      Uri.parse("$baseUrl/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(donationData),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print("Erro ao atualizar doação: ${response.statusCode}");
      return null;
    }
  }

  // Atualizar parcialmente uma doação (PATCH)
  Future<Map<String, dynamic>?> patchDonation(
    int id,
    Map<String, dynamic> fields,
  ) async {
    final response = await http.patch(
      Uri.parse("$baseUrl/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(fields),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print("Erro ao atualizar parcialmente: ${response.statusCode}");
      return null;
    }
  }

  // Deletar uma doação
  Future<bool> deleteDonation(int id) async {
    final response = await http.delete(Uri.parse("$baseUrl/$id"));

    if (response.statusCode == 204) {
      return true;
    } else {
      print("Erro ao deletar doação: ${response.statusCode}");
      return false;
    }
  }
}
