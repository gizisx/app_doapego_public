// lib/screens/register_screen.dart
import 'package:app_doapego/utils/colors.dart';
import 'package:flutter/material.dart';

class Cadastro extends StatefulWidget {
  const Cadastro({super.key});

  @override
  State<Cadastro> createState() => _CadastroState();
}

class SenhaFormField extends StatefulWidget {
  final TextEditingController controller;
  final String? erro;

  SenhaFormField({super.key, required this.controller, this.erro});

  @override
  State<SenhaFormField> createState() => _SenhaFormFieldState();
}

class _SenhaFormFieldState extends State<SenhaFormField> {
  bool _visivel = false;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: !_visivel,
      cursorColor: AppColors.cinzaEscuro,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 16,
        color: AppColors.cinzaEscuro2,
      ),
      decoration: InputDecoration(
        hintText: 'Digite sua senha',
        hintStyle: const TextStyle(
          color: AppColors.cinzaClaro,
          fontFamily: 'Poppins',
          fontSize: 16,
        ),
        errorText: widget.erro,
        errorStyle: const TextStyle(
          color: AppColors.vermelhoEscuro1,
          fontFamily: 'Poppins',
          fontSize: 14,
          fontWeight: FontWeight.w600,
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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        suffixIcon: IconButton(
          icon: Icon(
            _visivel ? Icons.visibility : Icons.visibility_off,
            color: AppColors.cinzaEscuro,
          ),
          onPressed: () => setState(() => _visivel = !_visivel),
          tooltip: _visivel ? 'Ocultar senha' : 'Mostrar senha',
        ),
      ),
    );
  }
}

class _CadastroState extends State<Cadastro> {
  final emailController = TextEditingController();
  final senhaController = TextEditingController();
  final nomeController = TextEditingController();
  final cpfController = TextEditingController();
  final cepController = TextEditingController();
  final estadoController = TextEditingController();
  final cidadeController = TextEditingController();
  final bairroController = TextEditingController();
  final logradouroController = TextEditingController();
  final numeroController = TextEditingController();
  final complementoController = TextEditingController();

  String? _nomeErro;
  String? _emailErro;
  String? _senhaErro;
  String? _cpfErro;
  String? _cepErro;
  String? _estadoErro;
  String? _cidadeErro;
  String? _bairroErro;
  String? _logradouroErro;
  String? _numeroErro;

  bool isEmailValid(String email) {
    return RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(email);
  }

  bool isCpfValido(String cpf) {
    final digits = cpf.replaceAll(RegExp(r'\D'), '');
    return digits.length == 11;
  }

  String formatCpf(String cpf) {
    final digits = cpf.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 11) return cpf;
    return '${digits.substring(0, 3)}.${digits.substring(3, 6)}.${digits.substring(6, 9)}-${digits.substring(9)}';
  }

  String? validarCep(String cep) {
    final digits = cep.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Informe o CEP';
    if (digits.length != 8) return 'CEP inválido';
    return null;
  }

  String formatarCep(String cep) {
    final digits = cep.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 8) return cep;
    return '${digits.substring(0, 5)}-${digits.substring(5)}';
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final buttonWidth = screenWidth * 0.4;
    const double fieldSpacing = 16;

    TextStyle labelStyle = const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.cinzaEscuro,
    );

    TextStyle inputStyle = const TextStyle(
      fontFamily: 'Poppins',
      fontSize: 16,
      color: AppColors.cinzaEscuro2,
    );

    InputDecoration fieldDecoration(String hint, {String? erro}) {
      return InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: AppColors.cinzaClaro,
          fontFamily: 'Poppins',
          fontSize: 16,
        ),
        errorText: erro,
        errorStyle: const TextStyle(
          color: AppColors.vermelhoEscuro1,
          fontFamily: 'Poppins',
          fontSize: 14,
          fontWeight: FontWeight.w600,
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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      );
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'DOAPEGO',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Nunito',
                    color: AppColors.amareloClaro,
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.05),
              const Center(
                child: Text(
                  'CADASTRO',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins',
                    color: AppColors.verdeEscuro1,
                  ),
                ),
              ),
              SizedBox(height: screenHeight * 0.04),

              // ---------- PRIMEIRA CAIXA ----------
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.4),
                      offset: const Offset(-4, -4),
                      blurRadius: 6,
                    ),
                    BoxShadow(
                      color: AppColors.cinzaEscuro2.withOpacity(0.25),
                      offset: const Offset(4, 4),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nome completo', style: labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: nomeController,
                      style: inputStyle,
                      decoration: fieldDecoration(
                        'Digite seu nome',
                        erro: _nomeErro,
                      ),
                    ),
                    const SizedBox(height: fieldSpacing),

                    Text('CPF', style: labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: cpfController,
                      style: inputStyle,
                      keyboardType: TextInputType.number,
                      decoration: fieldDecoration(
                        '___.___.___-__',
                        erro: _cpfErro,
                      ),
                      onChanged: (text) {
                        setState(() {
                          cpfController.text = formatCpf(cpfController.text);
                          cpfController.selection = TextSelection.fromPosition(TextPosition(offset: cpfController.text.length));
                        });
                      },
                    ),
                    const SizedBox(height: fieldSpacing),

                    Text('E-mail', style: labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: emailController,
                      style: inputStyle,
                      keyboardType: TextInputType.emailAddress,
                      decoration: fieldDecoration(
                        'Digite seu email',
                        erro: _emailErro,
                      ),
                    ),
                    const SizedBox(height: fieldSpacing),

                    Text('Senha', style: labelStyle),
                    const SizedBox(height: 8),
                    SenhaFormField(
                      controller: senhaController,
                      erro: _senhaErro,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ---------- SEGUNDA CAIXA (ENDEREÇO) ----------
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.4),
                      offset: const Offset(-4, -4),
                      blurRadius: 6,
                    ),
                    BoxShadow(
                      color: AppColors.cinzaEscuro2.withOpacity(0.25),
                      offset: const Offset(4, 4),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CEP', style: labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: cepController,
                      style: inputStyle,
                      keyboardType: TextInputType.number,
                      decoration: fieldDecoration('00000-000', erro: _cepErro),
                      onChanged: (text) {
                        setState(() {
                          cepController.text = formatarCep(cepController.text);
                          cepController.selection = TextSelection.fromPosition(TextPosition(offset: cepController.text.length));
                        });
                      },
                    ),
                    const SizedBox(height: fieldSpacing),

                    Text('Estado', style: labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: estadoController,
                      style: inputStyle,
                      decoration: fieldDecoration('Digite seu estado', erro: _estadoErro),
                    ),
                    const SizedBox(height: fieldSpacing),

                    Text('Cidade', style: labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: cidadeController,
                      style: inputStyle,
                      decoration: fieldDecoration('Digite sua cidade', erro: _cidadeErro),
                    ),
                    const SizedBox(height: fieldSpacing),

                    Text('Bairro', style: labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: bairroController,
                      style: inputStyle,
                      decoration: fieldDecoration('Digite seu bairro', erro: _bairroErro),
                    ),
                    const SizedBox(height: fieldSpacing),

                    Text('Logradouro', style: labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: logradouroController,
                      style: inputStyle,
                      decoration: fieldDecoration('Digite o logradouro', erro: _logradouroErro),
                    ),
                    const SizedBox(height: fieldSpacing),

                    Text('Número', style: labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: numeroController,
                      style: inputStyle,
                      keyboardType: TextInputType.number,
                      decoration: fieldDecoration('Digite o número', erro: _numeroErro),
                    ),
                    const SizedBox(height: fieldSpacing),

                    Text('Complemento', style: labelStyle),
                    const SizedBox(height: 8),
                    TextField(
                      controller: complementoController,
                      style: inputStyle,
                      decoration: fieldDecoration('Digite o complemento'),
                    ),
                  ],
                ),
              ),

              SizedBox(height: screenHeight * 0.04),

              // Botão CADASTRAR
              Center(
                child: SizedBox(
                  width: buttonWidth,
                  height: 49,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _nomeErro = nomeController.text.isEmpty ? 'Informe seu nome' : null;
                        _emailErro = emailController.text.isEmpty
                            ? 'Informe seu e-mail'
                            : (!isEmailValid(emailController.text) ? 'E-mail inválido' : null);
                        _cpfErro = cpfController.text.isEmpty
                            ? 'Informe o CPF'
                            : (!isCpfValido(cpfController.text) ? 'CPF inválido' : null);
                        _senhaErro = senhaController.text.isEmpty
                            ? 'Informe a senha'
                            : (senhaController.text.length < 6 || senhaController.text.length > 20
                                ? 'Senha deve ter entre 6 e 20 caracteres'
                                : null);

                        if (_cpfErro == null) {
                          cpfController.text = formatCpf(cpfController.text);
                        }

                        _cepErro = validarCep(cepController.text);
                        if (_cepErro == null) {
                          cepController.text = formatarCep(cepController.text);
                        }

                        _estadoErro = estadoController.text.isEmpty ? 'Informe o Estado' : null;
                        _cidadeErro = cidadeController.text.isEmpty ? 'Informe a Cidade' : null;
                        _bairroErro = bairroController.text.isEmpty ? 'Informe o Bairro' : null;
                        _logradouroErro = logradouroController.text.isEmpty ? 'Informe o Logradouro' : null;
                        _numeroErro = numeroController.text.isEmpty ? 'Informe o Número' : null;
                      });

                      if (_nomeErro == null &&
                          _emailErro == null &&
                          _cpfErro == null &&
                          _senhaErro == null &&
                          _cepErro == null &&
                          _estadoErro == null &&
                          _cidadeErro == null &&
                          _bairroErro == null &&
                          _logradouroErro == null &&
                          _numeroErro == null) {
                        Navigator.pushNamed(context, '/home');
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.vermelhoEscuro1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        'CADASTRAR',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 20,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Footer
              Center(
                child: Column(
                  children: [
                    const Text(
                      'Já possui uma conta?',
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Poppins',
                        color: AppColors.cinzaClaro,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/login'),
                      child: const Text(
                        'Entrar',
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
      ),
    );
  }
}
