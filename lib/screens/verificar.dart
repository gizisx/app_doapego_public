import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';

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
    if (args != null && args is String) {
      _emailRecebido = args;
    }
  }

  void _continuar() {
    final form = _formKey.currentState;
    if (form != null && form.validate()) {
      print('Código correto, exibindo diálogo.');
      _mostrarSucessoDialogo();
    } else {
      print('Código inválido, não exibe diálogo.');
    }
  }

  void _reenviarCodigo() {
    if (!_reenviarAtivo) return;

    setState(() {
      _reenviarAtivo = false;
    });

    print('Código reenviado para o e-mail $_emailRecebido.');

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

    Future.delayed(const Duration(seconds: 30), () {
      if (mounted) {
        setState(() {
          _reenviarAtivo = true;
        });
      }
    });
  }

  void _mostrarSucessoDialogo() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        print('Dialogo mostrado');
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: Colors.white,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 350),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 24,
                    horizontal: 16,
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'E-mail verificado com sucesso!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w600,
                      fontSize: 18,
                      color: AppColors.cinzaEscuro2,
                    ),
                  ),
                ),
                const Divider(
                  color: AppColors.cinzaClaro,
                  thickness: 1,
                  height: 1,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: 180,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: const RoundedRectangleBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      Navigator.pushNamed(context, '/novasenha');
                    },
                    child: const Text(
                      'CONTINUAR',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final larguraTela = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Form(
            key: _formKey,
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
                const SizedBox(height: 40),
                const Center(
                  child: Text(
                    'VERIFICAR E-MAIL',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.verdeEscuro1,
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'Informe o código de verificação\nque enviamos para o e-mail\n${_emailRecebido ?? "seu email"}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins',
                    color: AppColors.cinzaEscuro2,
                  ),
                ),
                const SizedBox(height: 24),
                const Align(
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
                TextFormField(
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
                    hintText: 'AB93CS',
                    counterText: "",
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    hintStyle: const TextStyle(
                      color: AppColors.cinzaClaro,
                      fontFamily: 'Poppins',
                      fontSize: 16,
                    ),
                    errorStyle: const TextStyle(
                      color: Colors.red,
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
                      borderSide: const BorderSide(
                        color: AppColors.cinzaEscuro,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.red),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.red),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Por favor, insira o código.';
                    }
                    if (value.trim().length != 6) {
                      return 'O código deve conter 6 caracteres.';
                    }
                    if (value.trim() != "123456") {
                      return 'Código inválido, tente novamente.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 96),
                SizedBox(
                  width: larguraTela * 0.8 > 216 ? 216 : larguraTela * 0.8,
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
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                          fontSize: 20,
                          height: 1.2,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 72),
                const Text(
                  'O código não chegou?',
                  style: TextStyle(
                    color: AppColors.cinzaClaro,
                    fontFamily: 'Poppins',
                    fontSize: 16,
                  ),
                ),
                TextButton(
                  onPressed: _reenviarAtivo ? _reenviarCodigo : null,
                  child: Text(
                    _reenviarAtivo
                        ? 'Reenviar código'
                        : 'Aguarde para reenviar...',
                    style: TextStyle(
                      color:
                          _reenviarAtivo
                              ? AppColors.cinzaEscuro2
                              : AppColors.cinzaClaro,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      decoration: TextDecoration.underline,
                      fontFamily: 'Poppins',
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
