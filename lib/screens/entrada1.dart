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
                fontSize: 24,
                color: AppColors.amareloClaro,
                fontWeight: FontWeight.w900,
                fontFamily: 'Nunito',

              ),
            ),

            const SizedBox(height: 180),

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

            const SizedBox(height: 120),

            // Título
            Text(
              'DOE ALEGRIA ÀS CRIANÇAS',
              style: TextStyle(
                fontSize: 24,
                fontFamily: 'Poppins',
                color: AppColors.verdeEscuro1,
                fontWeight: FontWeight.w900, // Verde escuro
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 12),

            // Subtítulo
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'No Doapego, você doa brinquedos para ONGs de forma fácil e segura.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.cinzaClaro,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Popppins',
                ),
              ),
            ),

            const SizedBox(height: 90),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment
                        .spaceBetween, // centraliza os botões no espaço
                children: [
                  SizedBox(
                    width: 120, // largura fixa para o botão PULAR
                    child: OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: AppColors.vermelhoClaro,
                          width: 2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: Text(
                        'PULAR',
                        style: TextStyle(
                          color: AppColors.vermelhoClaro,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20), // espaço entre os botões
                  SizedBox(
                    width: 120, // mesma largura para o botão PRÓXIMO
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.vermelhoClaro,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: const Text(
                        'PRÓXIMO',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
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
