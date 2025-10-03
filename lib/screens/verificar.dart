import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/widgets/custom_popup.dart'; // Import necessário

class VerificacaoEmailPage extends StatefulWidget {
  const VerificacaoEmailPage({super.key});

  @override
  _VerificacaoEmailPageState createState() => _VerificacaoEmailPageState();
}

class _VerificacaoEmailPageState extends State<VerificacaoEmailPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _codigoController = TextEditingController();
  bool _reenviarAtivo = true;
  String? _emailRecebido;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String) {
      _emailRecebido = args;
    }
  }

  void _continuar() {
    if (_formKey.currentState?.validate() == true) {
      if (_codigoController.text.trim() == "123456") {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => CustomPopup(
            title: "Sucesso!",
            message: "Seu e-mail foi verificado com sucesso!",
            type: PopupType.success,
            onConfirm: () {
              Navigator.of(context).pop(); // fecha o popup
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/novasenha', // rota da próxima tela
                (route) => false,
              );
            },
          ),
        );
      }
    }
  }

  void _reenviarCodigo() {
    if (!_reenviarAtivo) return;
    setState(() => _reenviarAtivo = false);

    // Mostrar SnackBar ao invés de CustomPopup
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 3),
        elevation: 10,
      ),
    );

    // Reabilita o botão após 30 segundos
    Future.delayed(const Duration(seconds: 30), () {
      if (mounted) setState(() => _reenviarAtivo = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final larguraTela = MediaQuery.of(context).size.width;
    final double buttonWidth = (larguraTela * 0.8 > 280 ? 280 : larguraTela * 0.8).toDouble();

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
                Navigator.pop(context);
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
                  'VERIFICAR E-MAIL',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.verdeEscuro1,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Informe o código de verificação\nque enviamos para o e-mail\n${_emailRecebido ?? "seu e-mail"}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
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
                    'Código',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cinzaEscuro,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: SizedBox(
                      width: double.infinity,
                      child: TextFormField(
                        controller: _codigoController,
                        keyboardType: TextInputType.text,
                        textCapitalization: TextCapitalization.characters,
                        maxLength: 6,
                        cursorColor: AppColors.cinzaEscuro,
                        style: const TextStyle(
                          fontSize: 16,
                          fontFamily: 'Poppins',
                          color: AppColors.cinzaEscuro2,
                        ),
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        decoration: InputDecoration(
                          hintText: 'Insira o código',
                          counterText: "",
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          hintStyle: const TextStyle(
                            color: AppColors.cinzaClaro,
                            fontFamily: 'Poppins',
                            fontSize: 16,
                          ),
                          errorStyle: const TextStyle(
                            color: AppColors.vermelhoEscuro1,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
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
                            borderSide: const BorderSide(color: AppColors.cinzaEscuro),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.vermelhoEscuro1, width: 2),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.vermelhoEscuro1, width: 2),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) return 'Por favor, insira o código.';
                          if (value.trim().length != 6) return 'O código deve conter 6 caracteres.';
                          if (value.trim() != "123456") return 'Código inválido, tente novamente.';
                          return null;
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 72),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _continuar,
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
                            'CONTINUAR',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 20,
                              height: 1.2,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'O código não chegou?',
                      style: TextStyle(
                        color: AppColors.cinzaClaro,
                        fontFamily: 'Poppins',
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextButton(
                      onPressed: _reenviarAtivo ? _reenviarCodigo : null,
                      child: Text(
                        _reenviarAtivo ? 'Reenviar código' : 'Aguarde para reenviar...',
                        style: TextStyle(
                          color: _reenviarAtivo ? AppColors.cinzaEscuro2 : AppColors.cinzaClaro,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          decoration: TextDecoration.underline,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
