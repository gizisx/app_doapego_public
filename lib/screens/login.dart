import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final senhaController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;

  bool isEmailValid(String email) {
    return RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(email);
  }

  // Função de simulação do login que retorna mensagens de erro semelhantes ao web.
  Future<String?> realizarLogin(String email, String senha) async {
    // Simulação de delay de conexão com o servidor.
    await Future.delayed(const Duration(seconds: 1));

    // Possíveis simulações de erro baseadas no conteúdo do e-mail.
    // Obs.: Os validadores inline já garantem que o e‑mail e a senha não estão vazios.
    if (email == "invalido@exemplo.com") {
      return "Requisição inválida. Verifique os dados e tente novamente.";
    }
    if (email == "desativada@exemplo.com") {
      return "Sua conta está desativada. Entre em contato com um administrador.";
    }
    if (email == "servererror@exemplo.com") {
      return "Erro interno no servidor. Tente novamente mais tarde.";
    }
    if (email == "naoconectado@exemplo.com") {
      return "Não foi possível conectar ao servidor.";
    }
    if (email == "inesperado@exemplo.com") {
      return "Ocorreu um erro inesperado. Tente novamente.";
    }
    // Login de sucesso quando as credenciais forem específicas.
    if (email == "usuario@exemplo.com" && senha == "senhaCorreta") {
      return null; // Sem erro, login sucedido.
    }
    // Caso padrão para erros de autenticação.
    return "E‑mail ou senha incorretos.";
  }

  void showErrorDialog(String message) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text(
              "Atenção",
              style: TextStyle(
                color: AppColors.verdeEscuro1,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              message,
              style: const TextStyle(
                color: AppColors.cinzaEscuro,
                fontFamily: 'Poppins',
              ),
            ),
            actions: [
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.vermelhoEscuro1,
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  "OK",
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  void _handleLogin() async {
    // Verificação dos validadores de formulário
    if (_formKey.currentState!.validate()) {
      setState(() {
        _loading = true;
      });
      var erro = await realizarLogin(
        emailController.text,
        senhaController.text,
      );
      setState(() {
        _loading = false;
      });
      if (erro != null) {
        showErrorDialog(erro);
      } else {
        Navigator.pushNamed(context, '/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const horizontalPadding = 24.0;
    const verticalPadding = 32.0;
    const fieldHeight = 56.0;
    const borderRadiusValue = 8.0;
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = screenWidth * 0.4;
    final screenHeight = MediaQuery.of(context).size.height;
    final isSmallScreen = screenWidth < 400;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Conteúdo principal rolável
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: verticalPadding,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: screenHeight * 0.03),
                      const Text(
                        'DOAPEGO',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Nunito',
                          color: AppColors.amareloClaro,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.080),
                      const Text(
                        'LOGIN',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                          color: AppColors.verdeEscuro1,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.06),
                      // Campo E-mail
                      Align(
                        alignment: Alignment.centerLeft,
                        child: const Text(
                          'E-mail',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaEscuro,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: fieldHeight,
                        child: TextFormField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          cursorColor: AppColors.cinzaEscuro,
                          decoration: InputDecoration(
                            hintText: 'example@email.com',
                            hintStyle: const TextStyle(
                              color: AppColors.cinzaClaro,
                              fontFamily: 'Poppins',
                              fontSize: 16,
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                borderRadiusValue,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                borderRadiusValue,
                              ),
                              borderSide: const BorderSide(
                                color: AppColors.cinzaClaro,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                borderRadiusValue,
                              ),
                              borderSide: const BorderSide(
                                color: AppColors.cinzaClaro,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                borderRadiusValue,
                              ),
                              borderSide: const BorderSide(
                                color: Colors.red,
                                width: 2.0,
                              ),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                borderRadiusValue,
                              ),
                              borderSide: const BorderSide(
                                color: Colors.red,
                                width: 2.0,
                              ),
                            ),
                          ),
                          style: const TextStyle(fontSize: 16),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor, informe seu e‑mail.';
                            }
                            if (!isEmailValid(value)) {
                              return 'E‑mail inválido. Insira um e‑mail no formato correto.';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Campo Senha
                      Align(
                        alignment: Alignment.centerLeft,
                        child: const Text(
                          'Senha',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                            color: AppColors.cinzaEscuro,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: fieldHeight,
                        child: TextFormField(
                          controller: senhaController,
                          obscureText: true,
                          cursorColor: AppColors.cinzaEscuro,
                          decoration: InputDecoration(
                            hintText: '******',
                            hintStyle: const TextStyle(
                              color: AppColors.cinzaClaro,
                              fontFamily: 'Poppins',
                              fontSize: 16,
                            ),
                            filled: true,
                            fillColor: Colors.grey[100],
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                borderRadiusValue,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                borderRadiusValue,
                              ),
                              borderSide: const BorderSide(
                                color: AppColors.cinzaClaro,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                borderRadiusValue,
                              ),
                              borderSide: const BorderSide(
                                color: AppColors.cinzaClaro,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                borderRadiusValue,
                              ),
                              borderSide: const BorderSide(
                                color: Colors.redAccent,
                                width: 2.0,
                              ),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                borderRadiusValue,
                              ),
                              borderSide: const BorderSide(
                                color: Colors.redAccent,
                                width: 2.0,
                              ),
                            ),
                          ),
                          style: const TextStyle(fontSize: 16),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor, informe sua senha.';
                            }
                            if (value.length < 6) {
                              return 'A senha deve ter pelo menos 6 caracteres.';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextButton(
                        onPressed:
                            () =>
                                Navigator.pushNamed(context, '/recuperarsenha'),
                        child: const Text(
                          'Esqueceu sua senha?',
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                            color: AppColors.cinzaEscuro2,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.050),
                      // Botão ENTRAR
                      SizedBox(
                        width: buttonWidth,
                        height: 48,
                        child: SizedBox(
                          child: ElevatedButton(
                            onPressed: _loading ? null : _handleLogin,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.vermelhoEscuro1,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child:
                                _loading
                                    ? const CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    )
                                    : const Text(
                                      'ENTRAR',
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 20,
                                        color: Colors.white,
                                      ),
                                    ),
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.050),
                    ],
                  ),
                ),
              ),
            ),

            // Footer fixo (vai ficar sempre embaixo)
            Padding(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                children: [
                  const Text(
                    'Ainda não tem uma conta?',
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Poppins',
                      color: AppColors.cinzaClaro,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, '/cadastro'),
                    child: const Text(
                      'Cadastrar',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        color: AppColors.cinzaEscuro2,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
