import 'package:app_doapego/screens/home.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:app_doapego/utils/colors.dart';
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
        Navigator.pushNamed(context, '/configuracoes');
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
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shadowColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 124,
        leadingWidth: 88,
        title: const Text(
          'Minhas Doações',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: AppColors.verdeEscuro1,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: FutureBuilder<List<Map<String, String>>>(
          future: _doacoesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(
                child: Text(
                  'Nenhuma doação encontrada.',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Poppins',
                    color: AppColors.cinzaClaro,
                  ),
                ),
              );
            }

            final doacoes = snapshot.data!;

            return Column(
              children: [
                const SizedBox(height: 16),
                Expanded(
                  child: NotificationListener<OverscrollIndicatorNotification>(
                    onNotification: (
                      OverscrollIndicatorNotification overscroll,
                    ) {
                      overscroll
                          .disallowIndicator(); // remove o efeito cinza azul do overscroll
                      return true;
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: doacoes.length,
                      itemBuilder: (context, index) {
                        final doacao = doacoes[index];

                        return GestureDetector(
                          onTap: () {
                            Navigator.pushNamed(context, '/verdoacao');
                            print(
                              "vc clicou na ${doacao['titulo']} uhullll parabens ",
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color.fromARGB(125, 224, 224, 224),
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
                                        MediaQuery.of(context).size.width *
                                        0.25,
                                    height:
                                        MediaQuery.of(context).size.width *
                                        0.25,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: 16.0,
                                        ),
                                        child: Text(
                                          doacao['titulo']!,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            fontFamily: 'Poppins',
                                            color: AppColors.preto,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.volunteer_activism,
                                            color: AppColors.verdeEscuro1,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            doacao['ong']!,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontFamily: 'Poppins',
                                              color: AppColors.verdeEscuro1,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.info_outline,
                                            color: AppColors.vermelhoEscuro1,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            '${doacao['status']}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontFamily: 'Poppins',
                                              color: AppColors.cinzaEscuro,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Align(
                                        alignment: Alignment.bottomRight,
                                        child: Text(
                                          '${doacao['data']}',
                                          style: const TextStyle(
                                            fontSize: 12,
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
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: SizedBox(
        width: 200,
        height: 48,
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
          child: const Text(
            'DOAR',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: Container(
        height: 72,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 1,
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.verdeEscuro1,
          unselectedItemColor: Colors.grey,
          elevation: 0,
          selectedFontSize: 16,
          unselectedFontSize: 14,
          iconSize: 32,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 0 ? Icons.home : Icons.home_outlined,
              ),
              label: 'Início',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 1
                    ? Icons.volunteer_activism
                    : Icons.volunteer_activism_outlined,
              ),
              label: 'Doações',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 2 ? Icons.person : Icons.person_outline,
              ),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
