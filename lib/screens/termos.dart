import 'package:app_doapego/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class Termos extends StatelessWidget {
  const Termos({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 100,        // maior altura do AppBar para mais espaço vertical
        leadingWidth: 70,           // seta bem próxima do título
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
        titleSpacing: 0,            // título grudado na seta
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
         mainAxisAlignment: MainAxisAlignment.start,
          children: const [
            SizedBox(height: 0),   // espaço extra acima do título
            Text(
              'DOAPEGO',
              style: TextStyle(
                fontFamily: 'Nunito',
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.amareloClaro,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 12),
            const Text(
              'Termos e condições\nde uso',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 34,
                fontWeight: FontWeight.w700,
                color: AppColors.verdeEscuro1,
              ),
            ),
            const SizedBox(height: 24),

            // Primeira caixa
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Text(
                'Doapego tem o compromisso de proteger a privacidade dos dados pessoais de todos os usuários do nosso aplicativo.\n\n'
                'Esta Política de Privacidade descreve como coletamos, usamos, protegemos e compartilhamos informações pessoais.',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                  color: AppColors.cinzaEscuro2,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Segunda caixa (completa)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Coleta e Uso de Dados:',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins',
                      color: AppColors.vermelhoEscuro1,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Coletamos informações básicas (como nome, e-mail e localização) apenas para facilitar as doações. '
                    'Seus dados são protegidos e não serão compartilhados com terceiros sem necessidade legal ou operacional.',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                      color: AppColors.cinzaEscuro2,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Direitos do Usuário:',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins',
                      color: AppColors.vermelhoEscuro1,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Você pode acessar, corrigir ou excluir seus dados a qualquer momento.',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                      color: AppColors.cinzaEscuro2,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Uso do App:',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins',
                      color: AppColors.vermelhoEscuro1,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'O aplicativo é exclusivo para doações de brinquedos. '
                    'É proibido usá-lo para fins comerciais, divulgar informações falsas ou agir de má-fé.',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                      color: AppColors.cinzaEscuro2,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Responsabilidade:',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins',
                      color: AppColors.vermelhoEscuro1,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'O app apenas conecta doadores e recebedores. '
                    'Não nos responsabilizamos pela qualidade dos brinquedos nem pelas interações entre os usuários.',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                      color: AppColors.cinzaEscuro2,
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Atualizações:',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins',
                      color: AppColors.vermelhoEscuro1,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Podemos modificar esta política a qualquer momento. '
                    'O uso contínuo do app significa que você concorda com os termos atualizados.',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                      color: AppColors.cinzaEscuro2,
                    ),
                  ),
                ],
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
          currentIndex: 2,
          selectedItemColor: const Color(0xFF1A4B3E),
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
