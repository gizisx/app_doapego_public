import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';

class VerificacaoEmailPage extends StatefulWidget {
  @override
  _VerificacaoEmailPageState createState() => _VerificacaoEmailPageState();
}

class _VerificacaoEmailPageState extends State<VerificacaoEmailPage> {
  final TextEditingController _codigoController = TextEditingController();

  void _continuar() {
    String codigo = _codigoController.text;
    print('Código digitado: $codigo');

    // Navega para a tela de nova senha (rota /novasenha)
    Navigator.pushNamed(context, '/novasenha');
  }

  void _reenviarCodigo() {
    print('Código reenviado para o e-mail.');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Código reenviado com sucesso!',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.verdeEscuro1,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        duration: const Duration(seconds: 3),
        elevation: 10,
      ),
    );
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
              const Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.only(top: 40.0),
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
              ),
              const SizedBox(height: 5),
              const SizedBox(height: 10),
              const Center(
                child: Text(
                  'VERIFICAR E-MAIL',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: AppColors.verdeEscuro1,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Informe o código de verificação\nque enviamos para o e-mail\nexemplo@email.com',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                  color: AppColors.cinzaEscuro2,
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Código',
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
                controller: _codigoController,
                decoration: InputDecoration(
                  hintText: 'AB93CS',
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
                keyboardType: TextInputType.text,
                cursorColor: AppColors.cinzaEscuro,
              ),
              const SizedBox(height: 100),
              SizedBox(
                width: 200,
                child: ElevatedButton(
                  onPressed: _continuar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.vermelhoEscuro1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(38),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    elevation: 0,
                  ),
                  child: const Text(
                    'CONTINUAR',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 300),
              const Text(
                'O código não chegou?',
                style: TextStyle(
                  color: AppColors.cinzaClaro,
                  fontFamily: 'Poppins',
                  fontSize: 14,
                ),
              ),
              TextButton(
                onPressed: _reenviarCodigo,
                child: const Text(
                  'Reenviar código',
                  style: TextStyle(
                    color: AppColors.cinzaEscuro2,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    decoration: TextDecoration.underline,
                    fontFamily: 'Poppins',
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
