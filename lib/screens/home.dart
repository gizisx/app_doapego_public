import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/screens/detalhesong.dart';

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
        Navigator.pushNamed(context, '/configuracoes');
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

        return data.map((item) => Ong(
          nome: item['nome'],
          local: item['local'],
          imagem: item['imagem'],
        )).toList();
      } else {
        throw Exception('Erro ao carregar ONGs do servidor');
      }
    } catch (e) {
      print('Erro na requisição: $e');
      // Fallback com dados locais
      return [
        Ong(nome: 'Ong Simulada 1', local: 'São Paulo, SP', imagem: 'assets/fotos/brinquedo.jpg'),
        Ong(nome: 'Ong Simulada 2', local: 'Rio de Janeiro, RJ', imagem: 'assets/fotos/brinquedo.jpg'),
        Ong(nome: 'Teste 1', local: 'Rio de Janeiro, RJ', imagem: 'assets/fotos/brinquedo.jpg'),
        Ong(nome: 'Ong Simulada 1', local: 'São Paulo, SP', imagem: 'assets/fotos/brinquedo.jpg'),
        Ong(nome: 'Ong Simulada 2', local: 'Rio de Janeiro, RJ', imagem: 'assets/fotos/brinquedo.jpg'),
        Ong(nome: 'Teste 1', local: 'Rio de Janeiro, RJ', imagem: 'assets/fotos/brinquedo.jpg'),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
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
              expandedHeight: 200,
              flexibleSpace: FlexibleSpaceBar(
                background: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: const [
                      Center(
                        child: Text(
                          'DOAPEGO',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: AppColors.amareloClaro,
                          ),
                        ),
                      ),
                      SizedBox(height: 32),
                      Center(
                        child: Text(
                          'Boas-vindas!',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.verdeEscuro1,
                          ),
                        ),
                      ),
                      SizedBox(height: 8),
                      Center(
                        child: Text(
                          'Doe brinquedos e transforme infâncias!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 16,
                            color: AppColors.cinzaClaro,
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
              toolbarHeight: 72,
              flexibleSpace: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: MouseRegion(
                    onEnter: (_) => setState(() => _isSearchHovered = true),
                    onExit: (_) => setState(() => _isSearchHovered = false),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Pesquisar ONGs...',
                        hintStyle: const TextStyle(
                          color: AppColors.cinzaClaro,
                          fontFamily: 'Poppins',
                        ),
                        prefixIcon: const Icon(Icons.search, color: AppColors.cinzaClaro),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.cinzaClaro),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.cinzaClaro),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.cinzaClaro, width: 2),
                        ),
                        filled: true,
                        fillColor: _isSearchHovered ? const Color.fromARGB(136, 241, 241, 241) : Colors.white,
                      ),
                      cursorColor: AppColors.cinzaEscuro,
                    ),
                  ),
                ),
              ),
            ),
            // Lista de ONGs
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              sliver: SliverToBoxAdapter(
                child: FutureBuilder<List<Ong>>(
                  future: _ongsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: AppColors.cinzaClaro),
                      );
                    } else if (snapshot.hasError) {
                      return const Center(child: Text('Erro ao carregar ONGs'));
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('Nenhuma ONG encontrada'));
                    } else {
                      final ongs = snapshot.data!;
                      return Column(
                        children: ongs.map((ong) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 24),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.asset(
                                    ong.imagem,
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 4),
                                        child: Text(
                                          ong.nome,
                                          style: const TextStyle(
                                            fontFamily: 'Poppins',
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: AppColors.cinzaEscuro,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          const Icon(Icons.location_on, size: 16, color: AppColors.verdeEscuro1),
                                          const SizedBox(width: 4),
                                          Text(
                                            ong.local,
                                            style: const TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 12,
                                              color: AppColors.cinzaClaro,
                                              
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          SizedBox(
                                            width: 96,
                                            child: ElevatedButton(
                                              onPressed: () => Navigator.pushNamed(context, '/doar'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: AppColors.vermelhoEscuro1,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(24),
                                                ),
                                                padding: const EdgeInsets.symmetric(vertical: 16), // reduz altura
                                              ),
                                              child: const Text(
                                                'DOAR',
                                                style: TextStyle(
                                                  fontFamily: 'Poppins',
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          SizedBox(
                                            width: 104,
                                            child: ElevatedButton(
                                              onPressed: () => Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (context) => DetalhesOng(
                                                    nomeOng: ong.nome,
                                                    localOng: ong.local,
                                                    imagemOng: ong.imagem,
                                                  ),
                                                ),
                                              ),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.white,
                                                foregroundColor: AppColors.vermelhoEscuro1,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(24),
                                                  side: const BorderSide(color: AppColors.vermelhoEscuro1),
                                                ),
                                                padding: const EdgeInsets.symmetric(vertical: 16), // reduz altura
                                              ),
                                              child: const Text(
                                                'VER MAIS',
                                                style: TextStyle(
                                                  fontFamily: 'Poppins',
                                                  fontWeight: FontWeight.bold,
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
            SliverPadding(padding: const EdgeInsets.only(bottom: 24)),
          ],
        ),
      ),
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
          iconSize: 30,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: Icon(_selectedIndex == 0 ? Icons.home : Icons.home_outlined),
              label: 'Início',
            ),
            BottomNavigationBarItem(
              icon: Icon(_selectedIndex == 1 ? Icons.volunteer_activism : Icons.volunteer_activism_outlined),
              label: 'Doações',
            ),
            BottomNavigationBarItem(
              icon: Icon(_selectedIndex == 2 ? Icons.person : Icons.person_outline),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
