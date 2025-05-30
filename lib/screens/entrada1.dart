import 'package:app_doapego/utils/colors.dart';
import 'package:flutter/material.dart';

class Entrada1 extends StatelessWidget {
  const Entrada1({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 32),

            // Logo DOAPEGO
            const Text(
              'DOAPEGO',
              style: TextStyle(
                fontSize: 26,
                color: AppColors.amareloClaro,
                fontWeight: FontWeight.w900,
                fontFamily: 'Nunito',

              ),
            ),

            const SizedBox(height: 120),

            // Imagem ilustrativa (por enquanto um container cinza)
            Container(
              height: 200,
              width: 200,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.toys,
                size: 64,
                color: Color.fromARGB(255, 216, 216, 216),
              ),
            ),

            const SizedBox(height: 100),

            // Título
            const Text(
              'DOE ALEGRIA ÀS CRIANÇAS',
              style: TextStyle(
                fontSize: 24,
                fontFamily: 'Poppins',
                color: AppColors.verdeEscuro2,
                fontWeight: FontWeight.w800, 
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            // Subtítulo
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'No Doapego, você doa brinquedos para ONGs de forma fácil e segura.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18.0,
                  color: AppColors.cinzaClaro,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins',
                ),
              ),
            ),

            const SizedBox(height: 100),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment
                        .spaceBetween, // centraliza os botões no espaço
                children: [
                  SizedBox(
                    width: 140, // largura fixa para o botão PULAR
                    child: OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: AppColors.vermelhoEscuro1,
                          width: 2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        'PULAR',
                        style: TextStyle(
                          color: AppColors.vermelhoEscuro1,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20), // espaço entre os botões
                  SizedBox(
                    width: 140, // mesma largura para o botão PRÓXIMO
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.vermelhoEscuro1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        'PRÓXIMO',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Indicadores de página
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildDot(true),
                _buildDot(false),
                _buildDot(false),
                _buildDot(false),
              ],
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildDot(bool isActive) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 10,
      width: 10,
      decoration: BoxDecoration(
        color: isActive ? AppColors.verdeEscuro1 : AppColors.cinza,
        shape: BoxShape.circle,
      ),
    );
  }
}
