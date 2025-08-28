import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/utils/custom_bottom_navbar.dart';

class DetalhesOng extends StatefulWidget {
  final String? nomeOng;
  final String? localOng;
  final String? imagemOng;

  const DetalhesOng({
    super.key,
    this.nomeOng,
    this.localOng,
    this.imagemOng,
  });

  @override
  State<DetalhesOng> createState() => _DetalhesOngState();
}

class _DetalhesOngState extends State<DetalhesOng> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      if (index == 1) {
        Navigator.pushNamed(context, '/minhasdoacoes');
      } else if (index == 0) {
        Navigator.pushNamed(context, '/home');
      } else if (index == 2) {
        Navigator.pushNamed(context, '/meuperfil');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            shadowColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            toolbarHeight: 104,
            automaticallyImplyLeading: false,
            pinned: true,
            title: const Text(
              'Detalhes da ONG',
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
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 16),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 32),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color.fromARGB(125, 224, 224, 224),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Foto da ONG
                      Container(
                        height: 200,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            'assets/fotos/faca.png',
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        widget.nomeOng ?? 'Criança Esperança e Prosperidade',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                          color: AppColors.cinzaEscuro,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Email:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaEscuro,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'ONGcriancaep@gmail.com',
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaClaro,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Telefone:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaEscuro,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '+55 (11) 99765-7636',
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaClaro,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Fundação:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaEscuro,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '15/04/2015',
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaClaro,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Endereço:',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaEscuro,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Rua alegria, n°22, Pioneiros,\nBalneário Camboriú/SC-88331-085',
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaClaro,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'A Criança Esperança e Prosperidade é uma ONG dedicada a levar alegria e dignidade a crianças em situação de vulnerabilidade social por meio da arrecadação e distribuição de brinquedos.\nNossa missão é transformar realidades, proporcionando momentos de felicidade e inclusão para pequenos que enfrentam desafios diários.',
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaClaro,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, '/doar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.vermelhoEscuro1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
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
                ),
                const SizedBox(height: 40),
              ]),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}