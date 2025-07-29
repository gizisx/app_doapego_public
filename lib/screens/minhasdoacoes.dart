import 'package:app_doapego/screens/home.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:http/http.dart' as http;

class Doacao {
  final String nome;
  final String categoria;
  final String imagem;
  final String ong;

  Doacao({required this.nome, required this.categoria, required this.imagem, required this.ong});
}

class MinhasDoacoes extends StatefulWidget {
  const MinhasDoacoes({super.key});

  @override
  State<MinhasDoacoes> createState() => _MinhasDoacoesState();
}

class _MinhasDoacoesState extends State<MinhasDoacoes> {
  late Future<List<Doacao>> _doacoesFuture;
  int _selectedIndex = 0;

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
      } else if (index == 1) {
        Navigator.pushNamed(context, '/doar');
      }
    });
  }

  Future<List<Doacao>> carregarDoacoes() async {
    final url = Uri.parse('https://exemplo.com/api/doacoes'); // trocar aqui depois

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        return data.map((item) => Doacao(
          nome: item['nome'],
          categoria: item['categoria'],
          imagem: item['imagem'],
          ong: item['ong'],
        )).toList();
      } else {
        throw Exception('Erro ao carregar doações do servidor');
      }
    } catch (e) {
      print('Erro na requisição: $e');
      // retorno com dados locais
      return [ // mudar aqui quando quiser que a lista fique vazia (ou não)
        //Doacao(nome: 'Doação Simulada 1', categoria: 'Brinquedos', imagem: 'assets/fotos/brinquedo.jpg', ong: 'Ong Simulada 1'),
        //Doacao(nome: 'Doação Simulada 2', categoria: 'Roupas', imagem: 'assets/fotos/roupa.jpg', ong: 'Ong Simulada 2'),
        //Doacao(nome: 'Teste 1', categoria: 'Alimentos', imagem: 'assets/fotos/alimento.jpg', ong: 'Ong Simulada 1'),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 96,
        leadingWidth: 72,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.cinzaEscuro3,
            size: 24,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        titleSpacing: 0,
        title: const Text(
          'DOAPEGO',
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.amareloClaro,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: FutureBuilder<List<Doacao>>(
          future: _doacoesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              // NÃO TEM DOAÇÕES: tela "vazia"
              return Column(
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    'Minhas doações',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: AppColors.verdeEscuro1,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Que tal espalhar alegria?\nFaça sua primeira doação!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w500,
                      color: AppColors.cinzaClaro,
                    ),
                  ),
                  const Spacer(flex: 2),
                  Center(
                    child: Icon(
                      Icons.card_giftcard,
                      size: 96,
                      color: Colors.grey.shade300,
                    ),
                  ),
                  const Spacer(flex: 3),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 200,
                        minWidth: 152,
                        minHeight: 48,
                      ),
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/doar');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.vermelhoEscuro1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(32),
                          ),
                        ),
                        child: const Text(
                          'DOAR',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              );
            } else {
              // TEM DOAÇÕES: lista de doações
              final doacoes = snapshot.data!;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    'Minhas doações',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: AppColors.verdeEscuro1,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: ListView.builder(
                      itemCount: doacoes.length,
                      itemBuilder: (context, index) {
                        final doacao = doacoes[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          child: ListTile(
                            leading: Image.asset(doacao.imagem, width: 56, height: 56, fit: BoxFit.cover),
                            title: Text(doacao.nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('${doacao.categoria} • ${doacao.ong}'),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            }
          },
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
          unselectedFontSize: 12,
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
