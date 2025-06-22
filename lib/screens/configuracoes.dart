import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';

class ConfiguracoesPage extends StatefulWidget {
  const ConfiguracoesPage({Key? key}) : super(key: key);

  @override
  State<ConfiguracoesPage> createState() => _ConfiguracoesPageState();
}

class _ConfiguracoesPageState extends State<ConfiguracoesPage> {
  int _selectedIndex = 2; // Perfil é o index 2

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;

    setState(() {
      _selectedIndex = index;
    });

    if (index == 0) {
      Navigator.pushNamed(context, '/inicio');
    } else if (index == 1) {
      Navigator.pushNamed(context, '/doar');
    } else if (index == 2) {
      // Já estamos no Perfil
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 32),
            const Center(
              child: Text(
                'DOAPEGO',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Nunito',
                  color: AppColors.amareloClaro,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Center(
              child: Text(
                'Configurações',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppColors.verdeEscuro1,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            const SizedBox(height: 50),

            // Botões de configuração
            ConfiguracaoBotao(
              icone: Icons.support_agent_outlined,
              texto: 'FAQ & Ajuda',
              onPressed: () {
                Navigator.pushNamed(context, '/verdoacao');
              },
            ),
            ConfiguracaoBotao(
              icone: Icons.article_outlined,
              texto: 'Termos e condições de uso',
              onPressed: () {
                Navigator.pushNamed(context, '/termos');
              },
            ),
            ConfiguracaoBotao(
              icone: Icons.person_remove_outlined,
              texto: 'Sair da conta',
              onPressed: () {},
            ),
            ConfiguracaoBotao(
              icone: Icons.no_accounts_outlined,
              texto: 'Deletar conta',
              onPressed: () {},
            ),

            const Spacer(),

            Padding(
              padding: const EdgeInsets.only(bottom: 20.0),
              child: Text(
                '© Doapego, 2025',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.cinzaClaro,
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom Navigation Bar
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

class ConfiguracaoBotao extends StatelessWidget {
  final IconData icone;
  final String texto;
  final VoidCallback onPressed;

  const ConfiguracaoBotao({
    Key? key,
    required this.icone,
    required this.texto,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cinza, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextButton(
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: onPressed,
        child: Row(
          children: [
            Icon(
              icone,
              color: Color(0xFFD83A6A),
              size: 24,
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Text(
                texto,
                style: const TextStyle(
                  fontSize: 18,
                  color: Color(0xFF4A4A4A),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
