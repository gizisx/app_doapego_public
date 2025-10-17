import 'dart:convert';
import 'package:app_doapego/config.dart';
import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/services/authservice.dart';
import 'package:app_doapego/widgets/custom_popup.dart';
import 'package:http/http.dart' as http;

class VerificarENovaSenhaPage extends StatefulWidget {
  const VerificarENovaSenhaPage({super.key});

  @override
  _VerificarENovaSenhaPageState createState() =>
      _VerificarENovaSenhaPageState();
}

class _VerificarENovaSenhaPageState extends State<VerificarENovaSenhaPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _codigoController = TextEditingController();
  final TextEditingController _senhaController = TextEditingController();
  final TextEditingController _confirmarSenhaController =
      TextEditingController();

  bool _senhaVisivel = false;
  bool _confirmarSenhaVisivel = false;
  bool _reenviarAtivo = true;
  bool _isLoading = false;
  String? _emailRecebido;

  String? _codigoErro;
  String? _senhaErro;
  String? _confirmarSenhaErro;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String) {
      _emailRecebido = args;
    }
  }

  Future<void> _redefinirSenha() async {
    setState(() {
      _codigoErro = null;
      _senhaErro = null;
      _confirmarSenhaErro = null;
    });

    String codigo = _codigoController.text.trim();
    String senha = _senhaController.text.trim();
    String confirmar = _confirmarSenhaController.text.trim();

    // Validações
    if (codigo.isEmpty) {
      setState(() => _codigoErro = 'Por favor, insira o código.');
      return;
    }
    if (codigo.length != 6) {
      setState(() => _codigoErro = 'O código deve conter 6 caracteres.');
      return;
    }
    if (senha.isEmpty) {
      setState(() => _senhaErro = 'Por favor, insira a senha.');
      return;
    }
    if (senha.length < 6 || senha.length > 20) {
      setState(() => _senhaErro = 'A senha deve ter entre 6 e 20 caracteres.');
      return;
    }
    if (confirmar.isEmpty) {
      setState(() => _confirmarSenhaErro = 'Por favor, confirme a senha.');
      return;
    }
    if (senha != confirmar) {
      setState(() {
        _senhaErro = 'As senhas não coincidem!';
        _confirmarSenhaErro = 'As senhas não coincidem!';
      });
      return;
    }

    if (_emailRecebido == null || _emailRecebido!.isEmpty) {
      _mostrarErroDialogo('E-mail não encontrado.');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/usuarios/email/${_emailRecebido!}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'senha': senha, 'codigo': codigo}),
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _mostrarSucessoDialogo();
      } else if (response.statusCode == 400) {
        setState(() => _codigoErro = 'Código inválido.');
      } else {
        _mostrarErroDialogo('Erro ao redefinir senha. Tente novamente.');
      }
    } catch (e) {
      _mostrarErroDialogo('Erro de conexão. Tente novamente.');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _reenviarCodigo() async {
    if (!_reenviarAtivo || _emailRecebido == null) return;
    setState(() => _reenviarAtivo = false);

    final erro = await AuthService.solicitarRedefinicaoSenha(_emailRecebido!);

    if (erro == null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (_) => CustomPopup(
              title: "Sucesso!",
              message: "Código reenviado com sucesso!",
              type: PopupType.success,
              onConfirm: () => Navigator.of(context).pop(),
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

    Future.delayed(const Duration(seconds: 30), () {
      if (mounted) setState(() => _reenviarAtivo = true);
    });
  }

  void _mostrarErroDialogo(String mensagem) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => CustomPopup(
            title: "Erro!",
            message: mensagem,
            type: PopupType.error,
            onConfirm: () => Navigator.of(context).pop(),
          ),
    );
  }

  void _mostrarSucessoDialogo() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => CustomPopup(
            title: "Sucesso!",
            message:
                "Senha redefinida com sucesso!\nFaça login com a nova senha.",
            type: PopupType.success,
            onConfirm: () {
              Navigator.of(context).pop();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final fieldSpacing = screenHeight * 0.02;

    return Scaffold(
      backgroundColor: Colors.white,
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
                Navigator.pushReplacementNamed(context, '/recuperarsenha');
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
                  'REDEFINIR SENHA',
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
                  'Informe o código enviado para\n${_emailRecebido ?? "seu e-mail"}\ne escolha uma nova senha',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins',
                    color: AppColors.cinzaEscuro2,
                  ),
                ),
                const SizedBox(height: 32),

                // Campo Código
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
                TextField(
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
                  decoration: InputDecoration(
                    hintText: 'Insira o código',
                    counterText: "",
                    errorText: _codigoErro,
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
                      borderSide: const BorderSide(
                        color: AppColors.cinzaEscuro,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: fieldSpacing),

                // Campo Nova Senha
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Nova senha',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cinzaEscuro,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _senhaController,
                  obscureText: !_senhaVisivel,
                  maxLength: 20,
                  cursorColor: AppColors.cinzaEscuro,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    color: AppColors.cinzaEscuro2,
                  ),
                  decoration: InputDecoration(
                    hintText: '******',
                    errorText: _senhaErro,
                    counterStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.cinzaClaro,
                    ),
                    hintStyle: const TextStyle(
                      color: AppColors.cinzaClaro,
                      fontFamily: 'Poppins',
                    ),
                    errorStyle: TextStyle(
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
                      borderSide: const BorderSide(
                        color: AppColors.cinzaEscuro,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _senhaVisivel ? Icons.visibility : Icons.visibility_off,
                        color: AppColors.cinzaEscuro,
                      ),
                      onPressed:
                          () => setState(() => _senhaVisivel = !_senhaVisivel),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                ),
                SizedBox(height: fieldSpacing * 0.1),

                // Campo Confirmar Senha
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Confirme a senha',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cinzaEscuro,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _confirmarSenhaController,
                  obscureText: !_confirmarSenhaVisivel,
                  maxLength: 20,
                  cursorColor: AppColors.cinzaEscuro,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 16,
                    color: AppColors.cinzaEscuro2,
                  ),
                  decoration: InputDecoration(
                    hintText: '******',
                    errorText: _confirmarSenhaErro,
                    counterStyle: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 12,
                      color: AppColors.cinzaClaro,
                    ),
                    hintStyle: const TextStyle(
                      color: AppColors.cinzaClaro,
                      fontFamily: 'Poppins',
                    ),
                    errorStyle: TextStyle(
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
                      borderSide: const BorderSide(
                        color: AppColors.cinzaEscuro,
                      ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _confirmarSenhaVisivel
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: AppColors.cinzaEscuro,
                      ),
                      onPressed:
                          () => setState(
                            () =>
                                _confirmarSenhaVisivel =
                                    !_confirmarSenhaVisivel,
                          ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                ),
                SizedBox(height: fieldSpacing * 2),

                // Botão Salvar
                SizedBox(
                  width: 280,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _redefinirSenha,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.vermelhoEscuro1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 0),
                      elevation: 0,
                    ),
                    child:
                        _isLoading
                            ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            )
                            : const Center(
                              child: Text(
                                'SALVAR',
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
                SizedBox(height: fieldSpacing * 3),

                // Reenviar código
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
