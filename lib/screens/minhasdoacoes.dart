import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:app_doapego/utils/colors.dart';

class MinhasDoacoesPage extends StatelessWidget {
  const MinhasDoacoesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 100,
        leadingWidth: 70,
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
        child: Column(
          children: [
            const SizedBox(height: 12),
            const Text(
              'Minhas doações',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 34,
                fontWeight: FontWeight.w700,
                color: AppColors.verdeEscuro1,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Que tal espalhar alegria?\nFaça sua primeira doação!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w500,
                color: AppColors.cinzaEscuro2,
              ),
            ),
            const Spacer(flex: 2),
            Center(
              child: Icon(
                Icons.card_giftcard,
                size: 100,
                color: Colors.grey.shade300,
              ),
            ),
            const Spacer(flex: 3),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 200,
                  minWidth: 150,
                  minHeight: 48,
                ),
                child: ElevatedButton(
                  onPressed: () {
                    // ação ao clicar no botão DOAR
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.vermelhoEscuro1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: const Text(
                    'DOAR',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: Colors.grey.shade300,
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: 1,
          selectedItemColor: AppColors.verdeEscuro1,
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Início',
            ),
            BottomNavigationBarItem(
              icon: FaIcon(FontAwesomeIcons.handHoldingHeart),
              label: 'Doações',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
