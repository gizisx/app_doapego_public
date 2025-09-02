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
      'asset': 'assets/fotos/doe.png',
      'title': 'DOE ALEGRIA ÀS CRIANÇAS',
      'text':
          'No Doapego, você doa brinquedos para ONGs de forma fácil e segura.',
    },
    {
      'asset': 'assets/fotos/escolha.png',
      'title': 'ESCOLHA A ONG IDEAL',
      'text': 'Encontre uma ONG próxima ou que seja mais fácil para você doar.',
    },
    {
      'asset': 'assets/fotos/entrega.png',
      'title': 'ENTREGA COMBINADA',
      'text':
          'A ONG e você podem combinar como será a entrega. O Doapego só conecta vocês!',
    },
    {
      'asset': 'assets/fotos/faca.png',
      'title': 'FAÇA A DIFERENÇA!',
      'text': 'Cadastre-se e dê um novo destino\npara seus brinquedos.',
    },
  ];

  void _nextPage() {
    if (_currentIndex < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushReplacementNamed(context, '/cadastro');
    }
  }

  void _skip() {
    _pageController.animateToPage(
      _pages.length - 1,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Widget _buildIndicator(bool isActive) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      width: isActive ? 16 : 8,
      height: isActive ? 16 : 8,
      decoration: BoxDecoration(
        color: isActive ? AppColors.verdeEscuro1 : AppColors.cinza,
        shape: BoxShape.circle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    // Utilizando porcentagens para width e height do container da imagem
    final imageContainerWidth = screenWidth * 0.65;
    final imageContainerHeight = screenHeight * 0.25;

    final buttonWidth = screenWidth * 0.32;
    final startButtonWidth = screenWidth * 0.48;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Center(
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
            ),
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
                        width: imageContainerWidth,
                        height: imageContainerHeight,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.asset(page['asset'], fit: BoxFit.cover),
                        ),
                      ),
                      const SizedBox(height: 72),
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
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          page['text'],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.cinzaClaro,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child:
                  _currentIndex == _pages.length - 1
                      ? Center(
                        child: SizedBox(
                          width: startButtonWidth,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _nextPage,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.vermelhoEscuro1,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(32),
                              ),
                              minimumSize: const Size.fromHeight(56),
                              padding: EdgeInsets.zero,
                            ),
                            child: const Text(
                              'COMEÇAR',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      )
                      : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: buttonWidth,
                            height: 48,
                            child: OutlinedButton(
                              onPressed: _skip,
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: AppColors.vermelhoEscuro1,
                                  width: 2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(32),
                                ),
                                minimumSize: const Size.fromHeight(56),
                                padding: EdgeInsets.zero,
                              ),
                              child: const Text(
                                'PULAR',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.vermelhoEscuro1,
                                  fontFamily: 'Poppins',
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: buttonWidth,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _nextPage,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.vermelhoEscuro1,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(32),
                                ),
                                minimumSize: const Size.fromHeight(56),
                                padding: EdgeInsets.zero,
                              ),
                              child: const Text(
                                'PRÓXIMO',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                  fontFamily: 'Poppins',
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => _buildIndicator(index == _currentIndex),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
