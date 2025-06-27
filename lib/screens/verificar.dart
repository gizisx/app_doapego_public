import 'package:flutter/material.dart';

void main() {
  runApp(VerificacaoEmailApp());
}

class VerificacaoEmailApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DOAPEGO',
      debugShowCheckedModeBanner: false,
      home: VerificacaoEmailPage(),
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
              SizedBox(height: 40),
              Text(
                'DOAPEGO',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD5A100),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'VERIFICAR E-MAIL',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF004B3F),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Informe o código de verificação\nque enviamos para o e-mail\nexemplo@email.com',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: Colors.black87),
              ),
              SizedBox(height: 30),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Código',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
              SizedBox(height: 8),
              TextField(
                controller: _codigoController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  hintText: 'AB93CS',
                ),
              ),
              SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _continuar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFB80000),
                    padding: EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Text(
                    'CONTINUAR',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Text(
                'O código não chegou?',
                style: TextStyle(fontSize: 14, color: Colors.black54),
              ),
              TextButton(
                onPressed: _reenviarCodigo,
                child: Text(
                  'Reenviar código',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF007BFF),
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