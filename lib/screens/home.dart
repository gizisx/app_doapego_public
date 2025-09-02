import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/screens/detalhesong.dart';
import 'package:app_doapego/utils/custom_bottom_navbar.dart';

class Ong {
  final String nome;
  final String local;
  final String imagem;

  Ong({required this.nome, required this.local, required this.imagem});
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late Future<List<Ong>> _ongsFuture;
  int _selectedIndex = 0;
  bool _isSearchHovered = false;

  @override
  void initState() {
    super.initState();
    _ongsFuture = carregarOngs();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      if (index == 2) {
        Navigator.pushNamed(context, '/meuperfil');
      } else if (index == 1) {
        Navigator.pushNamed(context, '/minhasdoacoes');
      }
    });
  }

  Future<List<Ong>> carregarOngs() async {
    final url = Uri.parse('https://exemplo.com/api/ongs'); // trocar aqui depois

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        return data
            .map(
              (item) => Ong(
                nome: item['nome'],
                local: item['local'],
                imagem: item['imagem'],
              ),
            )
            .toList();
      } else {
        throw Exception('Erro ao carregar ONGs do servidor');
      }
    } catch (e) {
      print('Erro na requisição: $e');
      // Fallback com dados locais
      return [
        Ong(
          nome: 'Ong Simulada 1',
          local: 'São Paulo, SP',
          imagem: 'assets/fotos/brinquedo.jpg',
        ),
        Ong(
          nome: 'Ong Simulada 2',
          local: 'Rio de Janeiro, RJ',
          imagem: 'assets/fotos/brinquedo.jpg',
        ),
        Ong(
          nome: 'Teste 1',
          local: 'Rio de Janeiro, RJ',
          imagem: 'assets/fotos/brinquedo.jpg',
        ),
        Ong(
          nome: 'Ong Simulada 1',
          local: 'São Paulo, SP',
          imagem: 'assets/fotos/brinquedo.jpg',
        ),
        Ong(
          nome: 'Ong Simulada 2',
          local: 'Rio de Janeiro, RJ',
          imagem: 'assets/fotos/brinquedo.jpg',
        ),
        Ong(
          nome: 'Teste 1',
          local: 'Rio de Janeiro, RJ',
          imagem: 'assets/fotos/brinquedo.jpg',
        ),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isMediumScreen = screenWidth < 600;
    final isDesktop = screenWidth > 800;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Cabeçalho principal
            SliverAppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Colors.white,
              elevation: 0,
              pinned: false,
              floating: false,
              expandedHeight: isSmallScreen ? 160 : 200,
              flexibleSpace: FlexibleSpaceBar(
                background: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? (screenWidth - 600) / 2 + 24 : 24.0,
                    vertical: 16,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Center(
                        child: Text(
                          'DOAPEGO',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: isSmallScreen ? 20 : 24,
                            fontWeight: FontWeight.w900,
                            color: AppColors.amareloClaro,
                          ),
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 24 : 32),
                      Center(
                        child: Text(
                          'Boas-vindas!',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: isSmallScreen ? 24 : 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.verdeEscuro1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          'Doe brinquedos e transforme infâncias!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: isSmallScreen ? 14 : 16,
                            color: AppColors.cinzaClaro,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Barra de pesquisa
            SliverAppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Colors.white,
              elevation: 0,
              pinned: true,
              toolbarHeight: isSmallScreen ? 64 : 72,
              flexibleSpace: Padding(
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? (screenWidth - 600) / 2 + 24 : 24,
                  16,
                  isDesktop ? (screenWidth - 600) / 2 + 24 : 24,
                  8,
                ),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    constraints:
                        isDesktop ? const BoxConstraints(maxWidth: 600) : null,
                    child: MouseRegion(
                      onEnter: (_) => setState(() => _isSearchHovered = true),
                      onExit: (_) => setState(() => _isSearchHovered = false),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Pesquisar ONGs...',
                          hintStyle: TextStyle(
                            color: AppColors.cinzaClaro,
                            fontFamily: 'Poppins',
                            fontSize: isSmallScreen ? 14 : 16,
                            fontWeight: FontWeight.bold,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: AppColors.cinzaClaro,
                            size: isSmallScreen ? 20 : 24,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.cinzaClaro,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.cinzaClaro,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.cinzaClaro,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        cursorColor: AppColors.cinzaEscuro,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Lista de ONGs
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? (screenWidth - 600) / 2 + 24 : 24,
                vertical: 16,
              ),
              sliver: SliverToBoxAdapter(
                child: Container(
                  constraints:
                      isDesktop ? const BoxConstraints(maxWidth: 600) : null,
                  child: FutureBuilder<List<Ong>>(
                    future: _ongsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.cinzaClaro,
                          ),
                        );
                      } else if (snapshot.hasError) {
                        return const Center(
                          child: Text('Erro ao carregar ONGs'),
                        );
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(
                          child: Text('Nenhuma ONG encontrada'),
                        );
                      } else {
                        final ongs = snapshot.data!;
                        return Column(
                          children:
                              ongs.map((ong) {
                                return Container(
                                  margin: EdgeInsets.only(
                                    bottom: isSmallScreen ? 16 : 24,
                                  ),
                                  padding: EdgeInsets.all(
                                    isSmallScreen ? 12 : 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.asset(
                                          ong.imagem,
                                          width: isSmallScreen ? 60 : 80,
                                          height: isSmallScreen ? 60 : 80,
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
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 4,
                                                  ),
                                              child: Text(
                                                ong.nome,
                                                style: TextStyle(
                                                  fontFamily: 'Poppins',
                                                  fontWeight: FontWeight.bold,
                                                  fontSize:
                                                      isSmallScreen ? 14 : 16,
                                                  color: AppColors.cinzaEscuro,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.location_on,
                                                  size: isSmallScreen ? 14 : 16,
                                                  color: AppColors.verdeEscuro1,
                                                ),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(
                                                    ong.local,
                                                    style: TextStyle(
                                                      fontFamily: 'Poppins',
                                                      fontSize:
                                                          isSmallScreen
                                                              ? 10
                                                              : 12,
                                                      color:
                                                          AppColors.cinzaClaro,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(
                                              height: isSmallScreen ? 12 : 16,
                                            ),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                Flexible(
                                                  child: SizedBox(
                                                    width:
                                                        isSmallScreen ? 80 : 96,
                                                    child: ElevatedButton(
                                                      onPressed:
                                                          () =>
                                                              Navigator.pushNamed(
                                                                context,
                                                                '/doar',
                                                              ),
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            AppColors
                                                                .vermelhoEscuro1,
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                24,
                                                              ),
                                                        ),
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              vertical:
                                                                  isSmallScreen
                                                                      ? 12
                                                                      : 16,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        'DOAR',
                                                        style: TextStyle(
                                                          fontFamily: 'Poppins',
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize:
                                                              isSmallScreen
                                                                  ? 10
                                                                  : 12,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Flexible(
                                                  child: SizedBox(
                                                    width:
                                                        isSmallScreen
                                                            ? 88
                                                            : 104,
                                                    child: ElevatedButton(
                                                      onPressed:
                                                          () => Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder:
                                                                  (
                                                                    context,
                                                                  ) => DetalhesOng(
                                                                    nomeOng:
                                                                        ong.nome,
                                                                    localOng:
                                                                        ong.local,
                                                                    imagemOng:
                                                                        ong.imagem,
                                                                  ),
                                                            ),
                                                          ),
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            Colors.white,
                                                        foregroundColor:
                                                            AppColors
                                                                .vermelhoEscuro1,
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                24,
                                                              ),
                                                          side: const BorderSide(
                                                            color:
                                                                AppColors
                                                                    .vermelhoEscuro1,
                                                          ),
                                                        ),
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              vertical:
                                                                  isSmallScreen
                                                                      ? 12
                                                                      : 16,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        'VER MAIS',
                                                        style: TextStyle(
                                                          fontFamily: 'Poppins',
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize:
                                                              isSmallScreen
                                                                  ? 10
                                                                  : 12,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                        );
                      }
                    },
                  ),
                ),
              ),
            ),
            SliverPadding(padding: const EdgeInsets.only(bottom: 24)),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}
