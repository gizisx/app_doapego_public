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

  bool isEmailValid(String email) {
    return RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(email);
  }

  @override
  Widget build(BuildContext context) {
    const horizontalPadding = 24.0;
    const verticalPadding = 32.0;
    const fieldHeight = 56.0;
    const borderRadiusValue = 8.0;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
              horizontal: horizontalPadding, vertical: verticalPadding),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.vertical,
            ),
            child: IntrinsicHeight(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 32),
                    const Text(
                      'DOAPEGO',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Nunito',
                        color: AppColors.amareloClaro,
                      ),
                    ),
                    const SizedBox(height: 32),
                    const Text(
                      'LOGIN',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                        color: AppColors.verdeEscuro1,
                      ),
                    ),
                    const SizedBox(height: 64),

                    // Campo Email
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
        borderRadius: BorderRadius.circular(borderRadiusValue),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusValue),
        borderSide: const BorderSide(color: AppColors.cinzaClaro),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusValue),
        borderSide: const BorderSide(color: AppColors.cinzaClaro),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusValue),
        borderSide: const BorderSide(color: Colors.red, width: 2.0),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusValue),
        borderSide: const BorderSide(color: Colors.red, width: 2.0),
      ),
    isDense: true,
    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16), // altura do campo
    errorStyle: TextStyle(
      fontSize: 16,
      height: 0.4, // diminui a altura da linha do texto de erro
      color: Colors.red,
    ),
  ),
  style: TextStyle(fontSize: 16),
  validator: (value) {
    if (value == null || value.isEmpty) {
      return 'Por favor, insira seu email';
    }
      if (!isEmailValid(value)) {
        return 'E-mail inválido';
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
        borderRadius: BorderRadius.circular(borderRadiusValue),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusValue),
        borderSide: const BorderSide(color: AppColors.cinzaClaro),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusValue),
        borderSide: const BorderSide(color: AppColors.cinzaClaro),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusValue),
        borderSide: const BorderSide(color: Colors.redAccent, width: 2.0),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusValue),
        borderSide: const BorderSide(color: Colors.redAccent, width: 2.0),
      ),
    isDense: true,
    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16), // altura do campo
    errorStyle: TextStyle(
      fontSize: 16,
      height: 0.4, // diminui a altura da linha do texto de erro
      color: Colors.red,
    ),
  ),
    validator: (value) {
      if (value == null || value.isEmpty) {
        return 'Por favor, insira sua senha';
      }
      return null;
    },
  ),
),

                    const SizedBox(height: 48),

                    TextButton(
                      onPressed: () =>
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

                    const SizedBox(height: 32),

                    // Botão ENTRAR
                    FractionallySizedBox(
                      widthFactor: 0.8,
                      child: SizedBox(
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              Navigator.pushNamed(context, '/home');
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.vermelhoEscuro1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(32),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: const Text(
                            'ENTRAR',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 24,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const Spacer(flex: 1),

                    const Text(
                      'Ainda não tem uma conta?',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Poppins',
                        color: AppColors.cinzaClaro,
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/cadastro'),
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
                    const SizedBox(height: 56),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
