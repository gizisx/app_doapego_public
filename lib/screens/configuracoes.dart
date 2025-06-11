import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';

class ConfiguracoesPage extends StatelessWidget {
  const ConfiguracoesPage({Key? key}) : super(key: key);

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
                        const SizedBox(height: 32),
            const Center(
              child: Text(
                'Configurações',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: AppColors.verdeEscuro1,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
            
            const SizedBox(height: 60),

            // Botão Editar Perfil
            ConfiguracaoBotao(
              icone: Icons.edit,
              texto: 'Editar perfil',
              onPressed: () {
                // ação de editar perfil
              },
            ),

            // Botão Alterar Senha
            ConfiguracaoBotao(
              icone: Icons.vpn_key,
              texto: 'Alterar senha',
              onPressed: () {
                // ação de alterar senha
              },
            ),

            // Botão Deletar Conta
            ConfiguracaoBotao(
              icone: Icons.visibility_off,
              texto: 'Deletar conta',
              onPressed: () {
                // ação de deletar conta
              },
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
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icone, color: Color(0xFFD83A6A), size: 20), // Rosa escuro
        label: Text(
          texto,
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF4A4A4A), // Cinza escuro
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          minimumSize: Size(double.infinity, 50),
          backgroundColor: Colors.white,
          elevation: 3,
          shadowColor: Colors.grey.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.centerLeft,
        ),
      ),
    );
  }
}
