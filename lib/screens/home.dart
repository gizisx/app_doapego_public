import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';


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

  @override
  void initState() {
    super.initState();
    _ongsFuture = carregarOngs();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      if (index == 2) {
        Navigator.pushNamed(context, '/');
      } else if (index == 1) {
        Navigator.pushNamed(context, '/doar');
      }
    });
  }

  Future<List<Ong>> carregarOngs() async {
    await Future.delayed(const Duration(seconds: 2));
    return [
      Ong(
        nome: 'Mundo Encantado',
        local: 'Barueri, SP',
        imagem: 'assets/fotos/brinquedo.jpg',
      ),
      Ong(
        nome: 'Criança Esperança e Prosperidade',
        local: 'Balneário Camboriú, SC',
        imagem: 'assets/fotos/brinquedo.jpg',
      ),
      Ong(
        nome: 'Ong 4',
        local: 'Recife, PE',
        imagem: 'assets/fotos/brinquedo.jpg',
      ),
      Ong(
        nome: 'Ong 5',
        local: 'Recife, PE',
        imagem: 'assets/fotos/brinquedo.jpg',
      ),
      Ong(
        nome: 'Ong 6',
        local: 'Recife, PE',
        imagem: 'assets/fotos/brinquedo.jpg',
      ),
      Ong(
        nome: 'Ong 7',
        local: 'Recife, PE',
        imagem: 'assets/fotos/brinquedo.jpg',
      ),
      Ong(
        nome: 'Ong 8',
        local: 'Recife, PE',
        imagem: 'assets/fotos/brinquedo.jpg',
      ),
      Ong(
        nome: 'Ong 9',
        local: 'Recife, PE',
        imagem: 'assets/fotos/brinquedo.jpg',
      ),
      Ong(
        nome: 'Ong 10',
        local: 'Recife, PE',
        imagem: 'assets/fotos/brinquedo.jpg',
      ),
      Ong(
        nome: 'Ong 11',
        local: 'Recife, PE',
        imagem: 'assets/fotos/brinquedo.jpg',
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // some qnd rola
            SliverAppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Colors.white,
              elevation: 0,
              pinned: false,
              floating: false,
              expandedHeight: 170,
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
                      SizedBox(height: 30),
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
                      SizedBox(height: 10),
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
            // barra de pesquisa fixa
            SliverAppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Colors.white,
              elevation: 0,
              pinned: true,
              toolbarHeight: 70,
              flexibleSpace: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Align(
                  alignment: Alignment.bottomCenter,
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
                      fillColor: Colors.white,
                    ),
                    cursorColor: AppColors.cinzaEscuro,
                  ),
                ),
              ),
            ),
            // lista de ONGs
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              sliver: SliverToBoxAdapter(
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
                      return const Center(child: Text('Erro ao carregar ONGs'));
                    } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text('Nenhuma ONG encontrada'));
                    } else {
                      final ongs = snapshot.data!;
                      return Column(
                        children: ongs.map((ong) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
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
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(top: 4, bottom: 4),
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
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.location_on, size: 16, color: AppColors.verdeEscuro1),
                                          const SizedBox(width: 4),
                                          Text(
                                            ong.local,
                                            style: const TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: 14,
                                              color: AppColors.cinzaClaro,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          ElevatedButton(
                                            onPressed: () {},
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
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          ElevatedButton(
                                            onPressed: () {},
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.white,
                                              foregroundColor: AppColors.vermelhoEscuro1,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(24),
                                                side: const BorderSide(color: AppColors.vermelhoEscuro1),
                                              ),
                                            ),
                                            child: const Text(
                                              'VER MAIS',
                                              style: TextStyle(
                                                fontFamily: 'Poppins',
                                                fontWeight: FontWeight.bold,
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
            // Adicione este SliverPadding extra para espaço no final:
            SliverPadding(
              padding: const EdgeInsets.only(bottom: 24),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        height: 70,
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
