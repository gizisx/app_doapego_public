import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/services/authservice.dart';
import 'package:app_doapego/widgets/custom_popup.dart';

class RecuperacaoSenhaPage extends StatefulWidget {
  const RecuperacaoSenhaPage({super.key});

  @override
  _RecuperacaoSenhaPageState createState() => _RecuperacaoSenhaPageState();
}

class _RecuperacaoSenhaPageState extends State<RecuperacaoSenhaPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  bool _validarCampoVazio = false;

  String? _validarEmail(String? value) {
    String email = value?.trim() ?? '';

    // Só mostra erro de campo vazio depois do botão pressionado
    if (_validarCampoVazio && email.isEmpty) {
      return 'Por favor, insira um e-mail';
    }

    final regexEmail = RegExp(
      r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@"
      r"[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?"
      r"(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*$",
    );

    // Erro de email inválido aparece sempre durante a digitação, se não vazio
    if (email.isNotEmpty && !regexEmail.hasMatch(email)) {
      return 'Por favor, insira um e-mail válido';
    }

    return null;
  }

  void _enviarCodigo() async {
    setState(() {
      _validarCampoVazio = true;
    });

    if (_formKey.currentState!.validate()) {
      String email = _emailController.text.trim();

      final erro = await AuthService.solicitarRedefinicaoSenha(email);

      if (erro == null) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder:
              (_) => CustomPopup(
                title: "Sucesso!",
                message: "Código de verificação enviado para seu e-mail.",
                type: PopupType.success,
                onConfirm: () {
                  Navigator.of(context).pop();
                  Navigator.pushNamed(
                    context,
                    '/verificar',
                    arguments: email, // Passa o email como argumento
                  );
                },
              ),
        );
      } else {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder:
              (_) => CustomPopup(
                title: "Erro!",
                message: erro,
                type: PopupType.error,
                onConfirm: () => Navigator.of(context).pop(),
              ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final double buttonWidth =
        (screenWidth * 0.8 > 280 ? 280 : screenWidth * 0.8).toDouble();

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
                color: Colors.black.withOpacity(0.0),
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
                Navigator.pushReplacementNamed(context, '/login');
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

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 8),
                const Text(
                  'RECUPERAÇÃO',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.verdeEscuro1,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Informe o e-mail associado à sua\nconta e clique em “enviar código”.\n\nUm código de verificação será\nenviado para o seu e-mail.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins',
                    color: AppColors.cinzaEscuro2,
                  ),
                ),
                const SizedBox(height: 38),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'E-mail',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cinzaEscuro,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  cursorColor: AppColors.cinzaEscuro,
                  style: const TextStyle(
                    fontSize: 16,
                    fontFamily: 'Poppins',
                    color: AppColors.cinzaEscuro2,
                  ),
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: _validarEmail,
                  decoration: InputDecoration(
                    hintText: 'Insira seu e-mail',
                    hintStyle: const TextStyle(
                      color: AppColors.cinzaClaro,
                      fontFamily: 'Poppins',
                      fontSize: 16,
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
                      borderSide: const BorderSide(
                        color: AppColors.cinzaEscuro,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: AppColors.vermelhoEscuro1,
                        width: 2,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: AppColors.vermelhoEscuro1,
                        width: 2,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    errorStyle: TextStyle(
                      color: AppColors.vermelhoEscuro1,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(height: 72),
                SizedBox(
                  width: buttonWidth,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _enviarCodigo,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.vermelhoEscuro1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 0),
                      elevation: 0,
                    ),
                    child: const Center(
                      child: Text(
                        'ENVIAR CÓDIGO',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 20,
                          height: 1.2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
