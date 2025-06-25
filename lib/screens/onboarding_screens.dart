import 'package:flutter/material.dart'; 
import 'package:app_doapego/utils/colors.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      'icon': Icons.toys,
      'title': 'DOE ALEGRIA ÀS CRIANÇAS',
      'text': 'No Doapego, você doa brinquedos para ONGs de forma fácil e segura.',
    },
    {
      'icon': Icons.volunteer_activism,
      'title': 'ESCOLHA A ONG IDEAL',
      'text': 'Encontre uma ONG próxima ou que seja mais fácil para você doar.',
    },
    {
      'icon': Icons.child_friendly,
      'title': 'ENTREGA COMBINADA',
      'text': 'A ONG e você podem combinar como será a entrega. O Doapego só conecta vocês!',
    },
    {
      'icon': Icons.diversity_1,
      'title': 'ENTREGA COMBINADA',
      'text': 'A ONG e você podem combinar como será a entrega. O Doapego só conecta vocês!',
    },
  ];

  void _nextPage() {
    if (_currentIndex < _pages.length - 1) {
      _pageController.nextPage(duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      Navigator.pushReplacementNamed(context, '/cadastro'); // TROQUE AQUI se quiser outra tela
    }
  }

  void _skip() {
    Navigator.pushReplacementNamed(context, '/cadastro'); // TROQUE AQUI também
  }

  Widget _buildIndicator(bool isActive) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: isActive ? 12 : 8,
      height: isActive ? 12 : 8,
      decoration: BoxDecoration(
        color: isActive ? AppColors.verdeEscuro1 : AppColors.cinza,
        shape: BoxShape.circle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // TOPO com DOAPEGO centralizado
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.center,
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
                ],
              ),
            ),

            // CONTEÚDO do PageView
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height: 200,
                        width: 200,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          page['icon'],
                          size: 80,
                          color: Colors.grey[400],
                        ),
                      ),
                      const SizedBox(height: 70),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          page['title'],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.verdeEscuro2,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          page['text'],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColors.cinzaClaro,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            // BOTÕES
            Padding(
        padding: const EdgeInsets.symmetric(horizontal: 48),
        child: _currentIndex == _pages.length - 1
      ? SizedBox(
              width: 160,
              height: 56,     
          child: ElevatedButton(
            onPressed: _nextPage,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.vermelhoEscuro1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
                  padding: EdgeInsets.zero,
                  minimumSize: Size(124, 56),   
            ),
            child: const Text(
              'COMEÇAR',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
                fontSize: 16,
                height: 1.2,
              ),
            ),
          ),
        )
      : Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // botão PULAR
            SizedBox(
              width: 124,
              height: 56,              
              child: OutlinedButton(
                onPressed: () {
                  _pageController.animateToPage(
                    _pages.length - 1,
                    duration: Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.vermelhoEscuro1, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  padding: EdgeInsets.zero,
                  minimumSize: Size(124, 56),                
                  ),
                child: Text(
                  'PULAR',
                  style: TextStyle(
                    color: AppColors.vermelhoEscuro1,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    height: 1.2,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),
            // botão PRÓXIMO
            SizedBox(
              width: 124,
              height: 56,
              child: ElevatedButton(
                onPressed: _nextPage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.vermelhoEscuro1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  padding: EdgeInsets.zero,
                  minimumSize: Size(124, 56),
                ),
                child: const Text(
                  'PRÓXIMO',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ],
        ),
),


            const SizedBox(height: 40),

            // Bolinhas (indicadores)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => _buildIndicator(index == _currentIndex),
              ),
            ),

            const SizedBox(height: 35),
          ],
        ),
      ),
    );
  }
}
