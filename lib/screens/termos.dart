import 'package:app_doapego/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:app_doapego/utils/custom_bottom_navbar.dart';

class Termos extends StatefulWidget {
  const Termos({super.key});

  @override
  State<Termos> createState() => _TermosState();
}

class _TermosState extends State<Termos> {
  int _selectedIndex = 2;

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _selectedIndex = index;
    });
    if (index == 0) {
      Navigator.pushNamed(context, '/home');
    } else if (index == 1) {
      Navigator.pushNamed(context, '/minhasdoacoes');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final baseWidth = 375.0;
    final verticalSpacing = screenHeight * 0.02;

    double scaleWidth(double size) {
      double scale = screenWidth / baseWidth;
      if (scale > 1) scale = 1;
      return size * scale;
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: scaleWidth(24)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: verticalSpacing * 2),

            // Header com altura suficiente para 3 linhas do título
            Container(
              height: 80, // Aumentei a altura para garantir que caibam 3 linhas
              child: Stack(
                children: [
                  // Seta à esquerda
                  Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.cinzaEscuro3,
                        size: 24,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),

                  // Título centralizado com quebra automática de linhas
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      width:
                          MediaQuery.of(context).size.width *
                          0.75, // Limita a largura para forçar a quebra
                      child: Text(
                        'Termos e condição de uso',
                        style: TextStyle(
                          fontSize:
                              screenWidth *
                              0.08, // Mantém o tamanho original da fonte
                          fontWeight: FontWeight.bold,
                          color: AppColors.verdeEscuro1,
                          fontFamily: 'Poppins',
                          height: 1.1, // Controla o espaçamento entre linhas
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 3, // Permite até 3 linhas
                        overflow:
                            TextOverflow
                                .visible, // Garante que o texto não seja cortado
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: scaleWidth(32)),

            SizedBox(height: scaleWidth(24)),

            Container(
              width: double.infinity,
              padding: EdgeInsets.all(scaleWidth(16)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(scaleWidth(16)),
                border: Border.all(color: Colors.grey.shade300),
                // boxShadow removido para topo claro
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
                // boxShadow removido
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
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}
