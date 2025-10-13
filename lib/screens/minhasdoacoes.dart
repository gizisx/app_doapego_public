import 'package:app_doapego/screens/home.dart';
import 'package:app_doapego/screens/verdoacao.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/utils/custom_bottom_navbar.dart';
import 'package:http/http.dart' as http;
import '../config.dart';
import 'package:app_doapego/services/donationservice.dart';
import 'package:app_doapego/services/authservice.dart';
import 'package:intl/intl.dart';

// 🔹 ADICIONE ESTA CLASSE NO SEU ARQUIVO minhasdoacoes.dart
class DonationData {
  final int id;
  final String nome;
  final String dataDoacao;
  final String status;
  final String categoriaDoacao;
  final int ongId;
  final String ongNome;
  final String usuarioNome;
  final String usuarioEmail;
  final List<String> imageUrls;

  DonationData({
    required this.id,
    required this.nome,
    required this.dataDoacao,
    required this.status,
    required this.categoriaDoacao,
    required this.ongId,
    required this.ongNome,
    required this.usuarioNome,
    required this.usuarioEmail,
    required this.imageUrls,
  });

  factory DonationData.fromJson(Map<String, dynamic> json) {
    // 🔹 GARANTIR QUE PEGAMOS AS FOTOS NA ORDEM CORRETA
    List<dynamic> arquivos = json['arquivosDoacao'] ?? [];
    List<String> imageUrls =
        arquivos.map((file) => file['link'] as String).toList();

    return DonationData(
      id: json['id'],
      nome: json['nome'],
      dataDoacao: json['dataDoacao'] ?? '',
      status: json['status'],
      categoriaDoacao: json['categoriaDoacao'],
      ongId: json['ongId'],
      ongNome: json['ongNome'],
      usuarioNome: json['usuarioNome'],
      usuarioEmail: json['usuarioEmail'],
      imageUrls: imageUrls,
    );
  }
}

class MinhasDoacoes extends StatefulWidget {
  const MinhasDoacoes({super.key});

  @override
  State<MinhasDoacoes> createState() => _MinhasDoacoesState();
}

class _MinhasDoacoesState extends State<MinhasDoacoes> {
  late Future<List<DonationData>> _doacoesFuture;
  int _selectedIndex = 1;

  @override
  void initState() {
    super.initState();
    _doacoesFuture = _carregarDoacoes();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      if (index == 2) {
        Navigator.pushNamed(context, '/meuperfil');
      } else if (index == 0) {
        Navigator.pushNamed(context, '/home');
      }
    });
  }

  Future<List<DonationData>> _carregarDoacoes() async {
    try {
      // 1. Pegar userId e token do usuário logado
      final userId = await AuthService.getUserId();
      final token = await AuthService.getToken();

      if (userId == null || token == null) {
        throw Exception("Usuário não logado");
      }

      // 2. Buscar todas as doações
      final response = await http.get(
        Uri.parse('$baseUrl/doacoes'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode != 200) {
        throw Exception("Erro ao buscar doações");
      }

      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final List<dynamic> items = data["items"];

      // 3. Buscar dados do usuário para pegar o email
      final userResponse = await http.get(
        Uri.parse('$baseUrl/usuarios/$userId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (userResponse.statusCode != 200) {
        throw Exception("Erro ao buscar dados do usuário");
      }

      final userData = jsonDecode(utf8.decode(userResponse.bodyBytes));
      final userEmail = userData['email'] as String;

      // 4. Filtrar apenas as doações do usuário logado
      final doacoesDoUsuario =
          items.where((item) {
            final itemUserEmail = item['usuarioEmail'] as String?;
            return itemUserEmail == userEmail;
          }).toList();

      // 5. Transformar em DonationData
      return doacoesDoUsuario
          .map<DonationData>((json) => DonationData.fromJson(json))
          .toList();
    } catch (e) {
      print("Erro ao carregar doações: $e");
      throw Exception("Erro ao carregar doações");
    }
  }

  String traduzirStatus(String status) {
    switch (status) {
      case 'ANALISE':
        return 'Em análise';
      case 'COLETADA':
        return 'Coletada';
      case 'RECUSADA':
        return 'Recusada';
      case 'PENDENTE':
        return 'Pendente';
      case 'CANCELADA':
        return 'Cancelada';
      default:
        return status; // caso venha algo inesperado
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isDesktop = screenWidth > 800;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header
          SafeArea(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: isSmallScreen ? 16 : 24,
              ),
              child: Stack(
                children: [
                  Center(
                    child: Text(
                      'Minhas Doações',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: isSmallScreen ? 24 : 32,
                        fontWeight: FontWeight.w700,
                        color: AppColors.verdeEscuro1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? (screenWidth - 600) / 2 + 24 : 24.0,
              ),
              child: Container(
                constraints:
                    isDesktop ? const BoxConstraints(maxWidth: 600) : null,
                child: FutureBuilder<List<DonationData>>(
                  future:
                      _doacoesFuture, // aqui está o Future que carrega do backend
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      print('Nenhuma doação retornada'); // DEBUG
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.toys,
                              size: isSmallScreen ? 80 : 100,
                              color: AppColors.cinzaClaro.withOpacity(0.5),
                            ),
                            SizedBox(height: isSmallScreen ? 16 : 24),
                            Text(
                              'Nenhuma doação encontrada',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: isSmallScreen ? 16 : 18,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w600,
                                color: AppColors.cinzaEscuro,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Que tal espalhar alegria?\nFaça sua primeira doação!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: isSmallScreen ? 14 : 16,
                                fontFamily: 'Poppins',
                                color: AppColors.cinzaClaro,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final doacoes = snapshot.data!;

                    return NotificationListener<
                      OverscrollIndicatorNotification
                    >(
                      onNotification: (
                        OverscrollIndicatorNotification overscroll,
                      ) {
                        overscroll.disallowIndicator();
                        return true;
                      },
                      child: ListView.builder(
                        padding: EdgeInsets.only(
                          top: 16,
                          bottom: isSmallScreen ? 100 : 120,
                        ),
                        itemCount: doacoes.length,
                        itemBuilder: (context, index) {
                          final doacao = doacoes[index];

                          // 🔹 DEBUG: Verificar ordem das fotos
                          print("=== 🔍 MINHAS DOAÇÕES - ${doacao.nome} ===");
                          for (int i = 0; i < doacao.imageUrls.length; i++) {
                            print(
                              "$i. ${doacao.imageUrls[i]} ${i == 0 ? '← PRINCIPAL' : ''}",
                            );
                          }

                          String dataFormatada = DateFormat(
                            'dd/MM/yyyy',
                          ).format(DateTime.parse(doacao.dataDoacao));
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder:
                                      (_) => VerDoacao(donationId: doacao.id),
                                ),
                              );

                              print(
                                "vc clicou na ${doacao.nome} uhullll parabens",
                              );
                            },
                            child: Container(
                              margin: EdgeInsets.symmetric(
                                vertical: isSmallScreen ? 6 : 8,
                              ),
                              padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color.fromARGB(
                                    125,
                                    224,
                                    224,
                                    224,
                                  ),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color.fromARGB(
                                      255,
                                      116,
                                      116,
                                      116,
                                    ).withOpacity(0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child:
                                        doacao.imageUrls.isNotEmpty
                                            ? Image.network(
                                              doacao.imageUrls[0],
                                              width:
                                                  isSmallScreen
                                                      ? screenWidth * 0.20
                                                      : screenWidth * 0.25,
                                              height:
                                                  isSmallScreen
                                                      ? screenWidth * 0.20
                                                      : screenWidth * 0.25,
                                              fit: BoxFit.cover,
                                            )
                                            : SizedBox(
                                              width:
                                                  isSmallScreen
                                                      ? screenWidth * 0.20
                                                      : screenWidth * 0.25,
                                              height:
                                                  isSmallScreen
                                                      ? screenWidth * 0.20
                                                      : screenWidth * 0.25,
                                              child: Icon(
                                                Icons.broken_image,
                                                color: AppColors.cinzaClaro,
                                                size: 40,
                                              ),
                                            ),
                                  ),
                                  SizedBox(width: isSmallScreen ? 12 : 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.only(
                                            top: isSmallScreen ? 8.0 : 16.0,
                                          ),
                                          child: Text(
                                            doacao.nome,
                                            style: TextStyle(
                                              fontSize: isSmallScreen ? 14 : 16,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Poppins',
                                              color: AppColors.preto,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        SizedBox(height: isSmallScreen ? 6 : 8),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.child_care,
                                              color: AppColors.verdeEscuro1,
                                              size: isSmallScreen ? 16 : 20,
                                            ),
                                            SizedBox(
                                              width: isSmallScreen ? 6 : 8,
                                            ),
                                            Expanded(
                                              child: Text(
                                                doacao.ongNome,
                                                style: TextStyle(
                                                  fontSize:
                                                      isSmallScreen ? 10 : 12,
                                                  fontFamily: 'Poppins',
                                                  color: AppColors.verdeEscuro1,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: isSmallScreen ? 6 : 8),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.info_outline,
                                              color: AppColors.vermelhoEscuro1,
                                              size: isSmallScreen ? 16 : 20,
                                            ),
                                            SizedBox(
                                              width: isSmallScreen ? 6 : 8,
                                            ),
                                            Expanded(
                                              child: Text(
                                                traduzirStatus(doacao.status),
                                                style: TextStyle(
                                                  fontSize:
                                                      isSmallScreen ? 10 : 12,
                                                  fontFamily: 'Poppins',
                                                  color: AppColors.cinzaEscuro,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: isSmallScreen ? 6 : 8),
                                        Align(
                                          alignment: Alignment.bottomRight,
                                          child: Text(
                                            DateFormat('dd/MM/yyyy').format(
                                              DateTime.parse(doacao.dataDoacao),
                                            ),
                                            style: TextStyle(
                                              fontSize: isSmallScreen ? 10 : 12,
                                              fontFamily: 'Poppins',
                                              color: AppColors.cinzaClaro,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: SizedBox(
        width: isSmallScreen ? 160 : 200,
        height: isSmallScreen ? 40 : 48,
        child: ElevatedButton(
          onPressed: () {
            Navigator.pushNamed(context, '/doar');
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.vermelhoEscuro1,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          child: Text(
            'DOAR',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: isSmallScreen ? 16 : 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}
