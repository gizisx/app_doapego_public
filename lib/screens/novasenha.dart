import 'dart:convert';
import 'package:app_doapego/config.dart';
import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/services/authservice.dart';
import 'package:app_doapego/widgets/custom_popup.dart';
import 'package:http/http.dart' as http;

class NovaSenhaPage extends StatefulWidget {
  const NovaSenhaPage({super.key});

  @override
  _NovaSenhaPageState createState() => _NovaSenhaPageState();
}

class _NovaSenhaPageState extends State<NovaSenhaPage> {
  final TextEditingController _senhaController = TextEditingController();
  final TextEditingController _confirmarSenhaController =
      TextEditingController();

  bool _senhaVisivel = false;
  bool _confirmarSenhaVisivel = false;
  bool _isLoading = false;

  String? _senhaErro;
  String? _confirmarSenhaErro;
  String? _email;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _carregarEmail();
  }

  void _carregarEmail() {
    final args = ModalRoute.of(context)?.settings.arguments;
    print('🔄 Args recebidos na NovaSenhaPage: $args');

    if (args is String) {
      _email = args;
    } else {
      _email = null;
    }

    if (_email == null) {
      Future.microtask(() {
        _mostrarErroDialogo('E-mail não recebido. Tente novamente.');
        Navigator.pop(context);
      });
    }
  }

  Future<void> _redefinirSenha() async {
    setState(() => _isLoading = true);

    final novaSenha = _senhaController.text.trim();

    if (_email == null || _email!.isEmpty) {
      _mostrarErroDialogo('E-mail não encontrado.');
      setState(() => _isLoading = false);
      return;
    }

    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/usuarios/email/${_email!}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'senha': novaSenha}),
      );

      print('📩 Status Code: ${response.statusCode}');
      print('📩 Response Body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        _mostrarSucessoDialogo();
      } else {
        _mostrarErroDialogo(
          'Erro ao redefinir senha. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      _mostrarErroDialogo('Erro de conexão: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _onSalvarPressed() {
    String senha = _senhaController.text.trim();
    String confirmar = _confirmarSenhaController.text.trim();

    setState(() {
      _senhaErro = null;
      _confirmarSenhaErro = null;
    });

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

    _redefinirSenha();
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
  void dispose() {
    _senhaController.dispose();
    _confirmarSenhaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final larguraTela = MediaQuery.of(context).size.width;
    final double buttonWidth =
        (larguraTela * 0.8 > 216 ? 216 : larguraTela * 0.8);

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
                Navigator.pushReplacementNamed(context, '/verificar');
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 8),
              const Text(
                'NOVA SENHA',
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
                'Escolha uma nova senha segura\ne clique em salvar.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                  color: AppColors.cinzaEscuro2,
                ),
              ),
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Senha',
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
                  counterStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.cinzaClaro,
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
              const SizedBox(height: 24),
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
                  counterStyle: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 12,
                    color: AppColors.cinzaClaro,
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
                              _confirmarSenhaVisivel = !_confirmarSenhaVisivel,
                        ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
              ),
              const SizedBox(height: 72),
              SizedBox(
                width: buttonWidth,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _onSalvarPressed,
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
            ],
          ),
        ),
      ),
    );
  }
}
