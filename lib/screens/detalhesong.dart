import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/utils/custom_bottom_navbar.dart';

class DetalhesOng extends StatefulWidget {
  final String? nomeOng;
  final String? localOng;
  final String? imagemOng;

  const DetalhesOng({super.key, this.nomeOng, this.localOng, this.imagemOng});

  @override
  State<DetalhesOng> createState() => _DetalhesOngState();
}

class _DetalhesOngState extends State<DetalhesOng> {
  int _selectedIndex = 0;

  // Dados locais da ONG
  final String _nomeOng = 'Criança Esperança e Prosperidade';
  final String _emailOng = 'ONGcriancaep@gmail.com';
  final String _telefoneOng = '+55 (11) 99765-7636';
  final String _fundacaoOng = '15/04/2015';
  final String _enderecoOng =
      'Rua alegria, n°22, Pioneiros,\nBalneário Camboriú/SC-88331-085';
  final String _descricaoOng =
      'A Criança Esperança e Prosperidade é uma ONG dedicada a levar alegria e dignidade a crianças em situação de vulnerabilidade social por meio da arrecadação e distribuição de brinquedos.\nNossa missão é transformar realidades, proporcionando momentos de felicidade e inclusão para pequenos que enfrentam desafios diários.';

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
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isMediumScreen = screenWidth < 600;
    final isDesktop = screenWidth > 800;

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            shadowColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            toolbarHeight: isSmallScreen ? 80 : 104,
            automaticallyImplyLeading: false,
            pinned: false,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new,
                color: AppColors.cinzaEscuro3,
                size: isSmallScreen ? 20 : 24,
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            title: Text(
              'Detalhes da ONG',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: isSmallScreen ? 24 : 32,
                fontWeight: FontWeight.w700,
                color: AppColors.verdeEscuro1,
              ),
            ),
            centerTitle: true,
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal:
                  isDesktop
                      ? (screenWidth - 600) / 2
                      : isSmallScreen
                      ? 4.0
                      : 8.0,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                SizedBox(height: isSmallScreen ? 12 : 16),
                Container(
                  constraints:
                      isDesktop ? const BoxConstraints(maxWidth: 600) : null,
                  margin: EdgeInsets.symmetric(
                    horizontal:
                        isDesktop
                            ? 0
                            : isSmallScreen
                            ? 16
                            : isMediumScreen
                            ? 24
                            : 32,
                  ),
                  padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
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
                        height:
                            isSmallScreen
                                ? 150
                                : isMediumScreen
                                ? 180
                                : 200,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            'assets/fotos/faca.png',
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 16 : 24),
                      Text(
                        _nomeOng,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isSmallScreen ? 16 : 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                          color: AppColors.cinzaEscuro,
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 16 : 24),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Email:',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 14 : 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaEscuro,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _emailOng,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 14 : 16,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaEscuro3,
                          ),
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 12 : 16),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Telefone:',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 14 : 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaEscuro,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _telefoneOng,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 14 : 16,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaEscuro3,
                          ),
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 12 : 16),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Fundação:',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 14 : 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaEscuro,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _fundacaoOng,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 14 : 16,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaEscuro3,
                          ),
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 12 : 16),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Endereço:',
                          style: TextStyle(
                            fontSize: isSmallScreen ? 14 : 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaEscuro,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _enderecoOng,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 14 : 16,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaEscuro3,
                          ),
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 16 : 24),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _descricaoOng,
                          textAlign: TextAlign.justify,
                          style: TextStyle(
                            fontSize: isSmallScreen ? 14 : 16,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaEscuro,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: isSmallScreen ? 16 : 24),
                Center(
                  child: SizedBox(
                    width:
                        isSmallScreen ? screenWidth * 0.50 : screenWidth * 0.40,
                    height: isSmallScreen ? 48 : 52,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, '/doar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.vermelhoEscuro1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40),
                        ),
                        padding: EdgeInsets.zero,
                        elevation: 2,
                      ),
                      child: Center(
                        child: Text(
                          'DOAR',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                            fontSize: isSmallScreen ? 20 : 24,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: isSmallScreen ? 24 : 40),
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
