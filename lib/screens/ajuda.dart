import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';

class AjudaPage extends StatefulWidget {
  const AjudaPage({super.key});

  @override
  State<AjudaPage> createState() => _AjudaPageState();
}

class _AjudaPageState extends State<AjudaPage> {
  int _selectedIndex = 2;

  final List<Map<String, String>> perguntasERespostas = [
    {
      'pergunta': 'Como posso fazer uma doação?',
      'resposta':
          'Para fazer uma doação, basta acessar a seção de doações no app e seguir as instruções para escolher os brinquedos e o destinatário.',
    },
    {
      'pergunta': 'Há um limite mínimo ou máximo de brinquedos para doar?',
      'resposta':
          'Não há limite mínimo ou máximo. Você pode doar a quantidade que desejar!',
    },
    {
      'pergunta': 'Posso acompanhar minhas doações realizadas?',
      'resposta':
          'Sim! Na seção de perfil, você pode acompanhar o status e histórico das suas doações.',
    },
    {
      'pergunta': 'O que fazer se eu esquecer minha senha?',
      'resposta':
          'Use a opção "Esqueci minha senha" na tela de login para redefinir sua senha por e-mail.',
    },
  ];

  List<bool> _expanded = [];

  @override
  void initState() {
    super.initState();
    _expanded = List<bool>.filled(perguntasERespostas.length, false);
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);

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

  void _toggleExpand(int index) {
    setState(() {
      _expanded[index] = !_expanded[index];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // AppBar com sombra sutil
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            toolbarHeight: 100,
            leadingWidth: 72,
            automaticallyImplyLeading: false,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: AppColors.cinzaEscuro3,
                size: 24,
              ),
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/configuracoes');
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
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Text(
              'Ajuda',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: MediaQuery.of(context).size.width < 360 ? 24 : 32,
                fontWeight: FontWeight.w700,
                color: AppColors.verdeEscuro1,
              ),
            ),
            const SizedBox(height: 40),

            // Perguntas com animação e acessibilidade
            ...List.generate(perguntasERespostas.length, (index) {
              final pergunta = perguntasERespostas[index]['pergunta']!;
              final resposta = perguntasERespostas[index]['resposta']!;
              final isExpanded = _expanded[index];

              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Semantics(
                  container: true,
                  label: 'Pergunta ${index + 1}: $pergunta',
                  hint:
                      isExpanded
                          ? 'Toque para recolher a resposta'
                          : 'Toque para ver a resposta',
                  child: InkWell(
                    onTap: () => _toggleExpand(index),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.cinzaClaro),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.help_outline,
                                color: AppColors.vermelhoEscuro1,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  pergunta,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.cinzaEscuro,
                                  ),
                                ),
                              ),
                              Icon(
                                isExpanded
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color: AppColors.vermelhoEscuro1,
                                size: 24,
                              ),
                            ],
                          ),
                          AnimatedCrossFade(
                            firstChild: const SizedBox.shrink(),
                            secondChild: Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Semantics(
                                label: 'Resposta',
                                child: Text(
                                  resposta,
                                  style: const TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.cinzaEscuro3,
                                  ),
                                ),
                              ),
                            ),
                            crossFadeState:
                                isExpanded
                                    ? CrossFadeState.showSecond
                                    : CrossFadeState.showFirst,
                            duration: const Duration(milliseconds: 300),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 24),
            const Text(
              'Há alguma dúvida que não foi respondida?\nEntre em contato: (11) 84002-8022',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                color: AppColors.cinzaClaro,
              ),
            ),
            const SizedBox(height: 32),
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
          unselectedFontSize: 16,
          iconSize: 32,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 0 ? Icons.home : Icons.home_outlined,
              ),
              label: 'Início',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 1
                    ? Icons.volunteer_activism
                    : Icons.volunteer_activism_outlined,
              ),
              label: 'Doações',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 2 ? Icons.person : Icons.person_outline,
              ),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
