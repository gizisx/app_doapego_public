import 'package:app_doapego/screens/home.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/utils/custom_bottom_navbar.dart';
import 'package:http/http.dart' as http;

class MinhasDoacoes extends StatefulWidget {
  const MinhasDoacoes({super.key});

  @override
  State<MinhasDoacoes> createState() => _MinhasDoacoesState();
}

class _MinhasDoacoesState extends State<MinhasDoacoes> {
  late Future<List<Map<String, String>>> _doacoesFuture;
  int _selectedIndex = 1;

  @override
  void initState() {
    super.initState();
    _doacoesFuture = carregarDoacoes();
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

  Future<List<Map<String, String>>> carregarDoacoes() async {
    await Future.delayed(const Duration(seconds: 1));
    return [
      {
        'titulo': 'Pelúcia de cabra',
        'ong': 'Criança Esperança',
        'status': 'Aprovado',
        'data': '22/03/2024',
        'imagem': 'assets/fotos/brinquedo.jpg',
      },
      {
        'titulo': 'Boneca de pano',
        'ong': 'Brinquedos do Bem',
        'status': 'Aguardando aprovação',
        'data': '15/02/2024',
        'imagem': 'assets/fotos/brinquedo.jpg',
      },
      {
        'titulo': 'Carrinho de brinquedo',
        'ong': 'Ação Solidária',
        'status': 'Recusado',
        'data': '10/01/2024',
        'imagem': 'assets/fotos/brinquedo.jpg',
      },
      {
        'titulo': 'Jogo de tabuleiro',
        'ong': 'Diversão para Todos',
        'status': 'Aguardando aprovação',
        'data': '05/12/2023',
        'imagem': 'assets/fotos/brinquedo.jpg',
      },
      {
        'titulo': 'Ursinho de pelúcia',
        'ong': 'Amigos da Criança',
        'status': 'Aprovado',
        'data': '20/11/2023',
        'imagem': 'assets/fotos/brinquedo.jpg',
      },
    ];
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
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.cinzaEscuro3,
                        size: isSmallScreen ? 20 : 24,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),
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
                child: FutureBuilder<List<Map<String, String>>>(
                  future: _doacoesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return Center(
                        child: Text(
                          'Nenhuma doação encontrada.',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 14 : 16,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaClaro,
                          ),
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

                          return GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/verdoacao',
                                arguments: 1,
                              );
                              print(
                                "vc clicou na ${doacao['titulo']} uhullll parabens ",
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
                                    child: Image.asset(
                                      doacao['imagem']!,
                                      width:
                                          isSmallScreen
                                              ? screenWidth * 0.20
                                              : screenWidth * 0.25,
                                      height:
                                          isSmallScreen
                                              ? screenWidth * 0.20
                                              : screenWidth * 0.25,
                                      fit: BoxFit.cover,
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
                                            doacao['titulo']!,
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
                                              Icons.volunteer_activism,
                                              color: AppColors.verdeEscuro1,
                                              size: isSmallScreen ? 16 : 20,
                                            ),
                                            SizedBox(
                                              width: isSmallScreen ? 6 : 8,
                                            ),
                                            Expanded(
                                              child: Text(
                                                doacao['ong']!,
                                                style: TextStyle(
                                                  fontSize:
                                                      isSmallScreen ? 10 : 12,
                                                  fontFamily: 'Poppins',
                                                  color: AppColors.verdeEscuro1,
                                                  fontWeight: FontWeight.bold,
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
                                                '${doacao['status']}',
                                                style: TextStyle(
                                                  fontSize:
                                                      isSmallScreen ? 10 : 12,
                                                  fontFamily: 'Poppins',
                                                  color: AppColors.cinzaEscuro,
                                                  fontWeight: FontWeight.bold,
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
                                            '${doacao['data']}',
                                            style: TextStyle(
                                              fontSize: isSmallScreen ? 10 : 12,
                                              fontFamily: 'Poppins',
                                              color: AppColors.cinzaClaro,
                                              fontWeight: FontWeight.bold,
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
