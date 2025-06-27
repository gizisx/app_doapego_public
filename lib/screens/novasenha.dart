import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';

class NovaSenhaPage extends StatefulWidget {
  @override
  _NovaSenhaPageState createState() => _NovaSenhaPageState();
}

class _NovaSenhaPageState extends State<NovaSenhaPage> {
  final TextEditingController _senhaController = TextEditingController();
  final TextEditingController _confirmarSenhaController = TextEditingController();

  void _salvarSenha() {
    String senha = _senhaController.text;
    String confirmar = _confirmarSenhaController.text;

    if (senha.isEmpty || confirmar.isEmpty) {
      print('Campos vazios');
      return;
    }

    if (senha != confirmar) {
      print('As senhas não coincidem!');
      return;
    }

    // Lógica para salvar a nova senha
    print('Nova senha salva: $senha');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              const Align(
                alignment: Alignment.topCenter,
                child: Text(
                  'DOAPEGO',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.amareloClaro,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              const SizedBox(height: 40),
              const Center(
                child: Text(
                  'NOVA SENHA',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: AppColors.verdeEscuro1,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Escolha uma nova senha segura\ne clique em salvar.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                  color: AppColors.cinzaEscuro2,
                ),
              ),
              const SizedBox(height: 70),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Senha',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cinzaEscuro,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _senhaController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: '******',
                  hintStyle: const TextStyle(
                    color: AppColors.cinzaClaro,
                    fontFamily: 'Poppins',
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.cinzaClaro),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.cinzaClaro),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.cinzaClaro),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                cursorColor: AppColors.cinzaEscuro,
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Confirme a senha',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cinzaEscuro,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _confirmarSenhaController,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: '******',
                  hintStyle: const TextStyle(
                    color: AppColors.cinzaClaro,
                    fontFamily: 'Poppins',
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.cinzaClaro),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.cinzaClaro),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: AppColors.cinzaClaro),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
                cursorColor: AppColors.cinzaEscuro,
              ),
              const SizedBox(height: 100),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: _salvarSenha,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.vermelhoEscuro1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(38),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    elevation: 0,
                  ),
                  child: const Text(
                    'SALVAR',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}