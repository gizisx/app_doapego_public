import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';

void main() {
  runApp(VerificacaoEmailApp());
}

class VerificacaoEmailApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DOAPEGO',
      debugShowCheckedModeBanner: false,
      home: VerificacaoEmailPage(), // Aqui a tela de verificação de e-mail
    );
  }
}

class VerificacaoEmailPage extends StatefulWidget {
  @override
  _VerificacaoEmailPageState createState() => _VerificacaoEmailPageState();
}

class _VerificacaoEmailPageState extends State<VerificacaoEmailPage> {
  final TextEditingController _codigoController = TextEditingController();

  void _continuar() {
    String codigo = _codigoController.text;
    // Aqui você pode validar ou enviar o código
    print('Código digitado: $codigo');
  }

  void _reenviarCodigo() {
    // Simula o reenvio do código
    print('Código reenviado para o e-mail.');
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
              // TEXTO DOAPEGO
              const Align(
                alignment: Alignment.topCenter,  // Alinha o texto ao centro
                child: Padding(
                  padding: EdgeInsets.only(top: 40.0),  // Espaçamento acima para centralizar
                  child: Text(
                    'DOAPEGO',
                    style: TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: AppColors.amareloClaro,  // Cor do "DOAPEGO"
                    ),
                  ),
                ),
              ),
              SizedBox(height: 5),  // Espaço abaixo do "DOAPEGO" para o próximo conteúdo

              // TEXTO VERIFICAR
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
              SizedBox(height: 20),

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
              SizedBox(height: 10),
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
              SizedBox(height: 8),

              // Caixa de entrada do código
              TextField(
                controller: _codigoController,
                decoration: InputDecoration(
                  hintText: 'AB93CS',  // Texto de dica para o código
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
              SizedBox(height: 100),  // Espaçamento aumentado entre o campo de código e o botão

              // Botão com largura reduzida e estilo ajustado
              SizedBox(
                width: 200,  // Largura do botão reduzida
                child: ElevatedButton(
                  onPressed: _continuar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.vermelhoEscuro1, // Cor do botão
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(38), // Borda arredondada maior
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    elevation: 0, // Sem elevação no botão
                  ),
                  child: const Text(
                    'CONTINUAR',  // Texto do botão
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins',
                      fontSize: 20,
                      color: Colors.white,  // Cor do texto no botão
                    ),
                  ),
                ),
              ),

              // Em vez de usar Spacer(), usamos SizedBox para controlar a distância
              SizedBox(height: 250),  // Ajuste o tamanho para o espaço acima dos textos

              // Texto de "O código não chegou?" e o botão "Reenviar código" na parte inferior
              Text(
                'O código não chegou?',
                style: TextStyle(
                  color: AppColors.cinzaClaro,
                  fontFamily: 'Poppins',
                  fontSize: 14,
                ),
              ),
              TextButton(
                onPressed: _reenviarCodigo,
                child: Text(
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
