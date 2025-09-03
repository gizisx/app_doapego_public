import 'package:app_doapego/utils/colors.dart';
import 'package:flutter/material.dart';

class Termos extends StatefulWidget {
  const Termos({super.key});

  @override
  State<Termos> createState() => _TermosState();
}

class _TermosState extends State<Termos> {
  int _selectedIndex = 2;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/home');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/minhasdoacoes');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/perfil');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final baseWidth = 375.0;

    double scaleWidth(double size) {
      double scale = screenWidth / baseWidth;
      if (scale > 1) scale = 1; // não aumenta além do tamanho original
      return size * scale;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: scaleWidth(102),
        leadingWidth: scaleWidth(72),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.cinzaEscuro3,
            size: scaleWidth(24),
          ),
          onPressed: () {
            Navigator.pushReplacementNamed(context, '/configuracoes');
          },
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 0),
            Text(
              'DOAPEGO',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: scaleWidth(24),
                fontWeight: FontWeight.bold,
                color: AppColors.amareloClaro,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: scaleWidth(24)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: scaleWidth(16)),
            Text(
              'Termos e condições\nde uso',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: screenWidth < 360 ? 24 : 32,
                fontWeight: FontWeight.w700,
                color: AppColors.verdeEscuro1,
              ),
            ),
            SizedBox(height: scaleWidth(24)),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(scaleWidth(16)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(scaleWidth(16)),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: scaleWidth(8),
                    offset: Offset(0, scaleWidth(2)),
                  ),
                ],
              ),
              child: Text(
                'Doapego tem o compromisso de proteger a privacidade dos dados pessoais de todos os usuários do nosso aplicativo.\n\n'
                'Esta Política de Privacidade descreve como coletamos, usamos, protegemos e compartilhamos informações pessoais.',
                style: TextStyle(
                  fontSize: scaleWidth(16),
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                  color: AppColors.cinzaEscuro2,
                ),
              ),
            ),
            SizedBox(height: scaleWidth(16)),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(scaleWidth(16)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(scaleWidth(16)),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: scaleWidth(8),
                    offset: Offset(0, scaleWidth(2)),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Coleta e Uso de Dados:',
                    style: TextStyle(
                      fontSize: scaleWidth(16),
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins',
                      color: AppColors.vermelhoEscuro1,
                    ),
                  ),
                  SizedBox(height: scaleWidth(8)),
                  Text(
                    'Coletamos informações básicas (como nome, e-mail e localização) apenas para facilitar as doações. '
                    'Seus dados são protegidos e não serão compartilhados com terceiros sem necessidade legal ou operacional.',
                    style: TextStyle(
                      fontSize: scaleWidth(16),
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                      color: AppColors.cinzaEscuro2,
                    ),
                  ),
                  SizedBox(height: scaleWidth(16)),
                  Text(
                    'Direitos do Usuário:',
                    style: TextStyle(
                      fontSize: scaleWidth(16),
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins',
                      color: AppColors.vermelhoEscuro1,
                    ),
                  ),
                  SizedBox(height: scaleWidth(8)),
                  Text(
                    'Você pode acessar, corrigir ou excluir seus dados a qualquer momento.',
                    style: TextStyle(
                      fontSize: scaleWidth(16),
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                      color: AppColors.cinzaEscuro2,
                    ),
                  ),
                  SizedBox(height: scaleWidth(16)),
                  Text(
                    'Uso do App:',
                    style: TextStyle(
                      fontSize: scaleWidth(16),
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins',
                      color: AppColors.vermelhoEscuro1,
                    ),
                  ),
                  SizedBox(height: scaleWidth(8)),
                  Text(
                    'O aplicativo é exclusivo para doações de brinquedos. '
                    'É proibido usá-lo para fins comerciais, divulgar informações falsas ou agir de má-fé.',
                    style: TextStyle(
                      fontSize: scaleWidth(16),
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                      color: AppColors.cinzaEscuro2,
                    ),
                  ),
                  SizedBox(height: scaleWidth(16)),
                  Text(
                    'Responsabilidade:',
                    style: TextStyle(
                      fontSize: scaleWidth(16),
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins',
                      color: AppColors.vermelhoEscuro1,
                    ),
                  ),
                  SizedBox(height: scaleWidth(8)),
                  Text(
                    'O app apenas conecta doadores e recebedores. '
                    'Não nos responsabilizamos pela qualidade dos brinquedos nem pelas interações entre os usuários.',
                    style: TextStyle(
                      fontSize: scaleWidth(16),
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                      color: AppColors.cinzaEscuro2,
                    ),
                  ),
                  SizedBox(height: scaleWidth(16)),
                  Text(
                    'Atualizações:',
                    style: TextStyle(
                      fontSize: scaleWidth(16),
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins',
                      color: AppColors.vermelhoEscuro1,
                    ),
                  ),
                  SizedBox(height: scaleWidth(8)),
                  Text(
                    'Podemos modificar esta política a qualquer momento. '
                    'O uso contínuo do app significa que você concorda com os termos atualizados.',
                    style: TextStyle(
                      fontSize: scaleWidth(16),
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                      color: AppColors.cinzaEscuro2,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: scaleWidth(32)),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        height: scaleWidth(72),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 1,
              blurRadius: scaleWidth(8),
              offset: Offset(0, -2),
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
          selectedFontSize: scaleWidth(16),
          unselectedFontSize: scaleWidth(16),
          iconSize: scaleWidth(32),
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: Icon(_selectedIndex == 0 ? Icons.home : Icons.home_outlined),
              label: 'Início',
            ),
            BottomNavigationBarItem(
              icon: Icon(_selectedIndex == 1
                  ? Icons.volunteer_activism
                  : Icons.volunteer_activism_outlined),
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
