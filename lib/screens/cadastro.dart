// lib/screens/register_screen.dart
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/services/authservice.dart';
import 'package:app_doapego/services/validation_service.dart';
import 'package:app_doapego/utils/unformat.dart';
import 'package:app_doapego/config.dart';
import 'package:app_doapego/widgets/custom_popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Cadastro extends StatefulWidget {
  const Cadastro({super.key});

  @override
  State<Cadastro> createState() => _CadastroState();
}

// Formatador de CPF
class CpfInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 11) digits = digits.substring(0, 11);

    String formatted = digits;
    if (digits.length >= 4 && digits.length <= 6) {
      formatted = '${digits.substring(0, 3)}.${digits.substring(3)}';
    } else if (digits.length > 6 && digits.length <= 9) {
      formatted =
          '${digits.substring(0, 3)}.${digits.substring(3, 6)}.${digits.substring(6)}';
    } else if (digits.length > 9) {
      formatted =
          '${digits.substring(0, 3)}.${digits.substring(3, 6)}.${digits.substring(6, 9)}-${digits.substring(9)}';
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

// Formatador de Telefone
class TelefoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 11) digits = digits.substring(0, 11);

    String formatted = digits;
    if (digits.length >= 3 && digits.length <= 6) {
      formatted = '(${digits.substring(0, 2)}) ${digits.substring(2)}';
    } else if (digits.length > 6 && digits.length <= 10) {
      formatted =
          '(${digits.substring(0, 2)}) ${digits.substring(2, 6)}-${digits.substring(6)}';
    } else if (digits.length == 11) {
      formatted =
          '(${digits.substring(0, 2)}) ${digits.substring(2, 7)}-${digits.substring(7)}';
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

// Formatador de CEP
class CepInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 8) digits = digits.substring(0, 8);
    String formatted = digits;
    if (digits.length > 5) {
      formatted = digits.substring(0, 5) + '-' + digits.substring(5);
    }
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class SenhaFormField extends StatefulWidget {
  final TextEditingController controller;
  final String? erro;

  const SenhaFormField({super.key, required this.controller, this.erro});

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
      maxLength: 20,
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
  final telefoneController = TextEditingController();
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
  String? _telefoneErro;
  String? _cepErro;
  String? _estadoErro;
  String? _cidadeErro;
  String? _bairroErro;
  String? _logradouroErro;
  String? _numeroErro;
  bool _carregando = false; // Controla o estado de loading do botão
  bool _cepValido = false; // Controla se o CEP foi validado com sucesso

  bool isEmailValid(String email) {
    return RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$").hasMatch(email);
  }

  Future<void> _validarCpf() async {
    if (cpfController.text.isEmpty) return;

    final cpfLimpo = cpfController.text.replaceAll(RegExp(r'[^0-9]'), '');

    // Verifica se tem pelo menos 11 dígitos
    if (cpfLimpo.length < 11) {
      setState(() {
        _cpfErro = 'CPF deve ter 11 dígitos';
      });
      return;
    }

    // Primeiro valida o formato do CPF
    final valido = _validarCpfLocal(cpfLimpo);
    if (!valido) {
      setState(() {
        _cpfErro = 'CPF inválido';
      });
      return;
    }

    // Se o CPF é válido, verifica se já existe no backend
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/usuarios/cpf/$cpfLimpo'),
      );

      if (response.statusCode == 200) {
        // CPF encontrado - já existe
        setState(() {
          _cpfErro = 'CPF já cadastrado';
        });
      } else if (response.statusCode == 404) {
        // CPF não encontrado - disponível
        setState(() {
          _cpfErro = null;
        });
      } else {
        // Outros status, apenas valida formato
        setState(() {
          _cpfErro = null;
        });
      }
    } catch (e) {
      // Se der erro, apenas valida formato
      setState(() {
        _cpfErro = null;
      });
    }
  }

  // Validação local de CPF
  bool _validarCpfLocal(String cpf) {
    if (cpf.length != 11) return false;
    if (RegExp(r'^(\d)\1*$').hasMatch(cpf)) return false;

    int soma = 0;
    for (int i = 0; i < 9; i++) {
      soma += int.parse(cpf[i]) * (10 - i);
    }
    int resto = soma % 11;
    int dv1 = resto < 2 ? 0 : 11 - resto;

    soma = 0;
    for (int i = 0; i < 10; i++) {
      soma += int.parse(cpf[i]) * (11 - i);
    }
    resto = soma % 11;
    int dv2 = resto < 2 ? 0 : 11 - resto;

    return int.parse(cpf[9]) == dv1 && int.parse(cpf[10]) == dv2;
  }

  Future<void> _validarEmail() async {
    if (emailController.text.isEmpty) return;

    final email = emailController.text.trim();

    // Primeiro valida o formato do email
    if (!isEmailValid(email)) {
      setState(() {
        _emailErro = 'E-mail inválido';
      });
      return;
    }

    // Se o email é válido, verifica se já existe no backend
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/usuarios/email/${Uri.encodeComponent(email)}'),
      );

      if (response.statusCode == 200) {
        // Email encontrado - já existe
        setState(() {
          _emailErro = 'E-mail já cadastrado';
        });
      } else if (response.statusCode == 404) {
        // Email não encontrado - disponível
        setState(() {
          _emailErro = null;
        });
      } else {
        // Outros status, apenas valida formato
        setState(() {
          _emailErro = null;
        });
      }
    } catch (e) {
      // Se der erro, apenas valida formato
      setState(() {
        _emailErro = null;
      });
    }
  }

  Future<void> _buscarCep() async {
    final cepTexto = cepController.text.replaceAll(RegExp(r'[^0-9]'), '');

    // Verifica se tem pelo menos 8 dígitos
    if (cepTexto.length < 8) {
      setState(() {
        _cepErro = 'CEP deve ter 8 dígitos';
        _cepValido = false;
      });
      return;
    }

    if (cepTexto.length != 8) return;

    try {
      final endereco = await ValidationService.buscarCep(cepTexto);
      if (endereco != null) {
        setState(() {
          estadoController.text = endereco['estado']!;
          cidadeController.text = endereco['cidade']!;
          bairroController.text = endereco['bairro']!;
          logradouroController.text = endereco['logradouro']!;
          _cepErro = null;
          _cepValido = true;
        });
      } else {
        setState(() {
          _cepErro = 'CEP inválido ';
          _cepValido = false;
        });
      }
    } catch (e) {
      setState(() {
        _cepErro = 'Erro ao buscar CEP';
        _cepValido = false;
      });
    }
  }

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
        fontSize: 12,
        fontWeight: FontWeight.w500,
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
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }

  // Acorda o backend hibernando
  Future<void> _acordarBackend() async {
    try {
      print('Acordando backend...');
      await http.get(Uri.parse('$baseUrl/usuarios'));
      print('Backend acordado!');
    } catch (e) {
      print('Erro ao acordar backend: $e');
    }
  }

  Future<void> _cadastrarUsuario() async {
    print('Botão clicado - iniciando cadastro'); // Debug

    // Acorda o backend primeiro
    await _acordarBackend();

    // Aguarda 3 segundos para o backend acordar
    await Future.delayed(const Duration(seconds: 3));

    setState(() {
      _nomeErro = nomeController.text.isEmpty ? 'Informe seu nome' : null;
      _emailErro =
          emailController.text.isEmpty
              ? 'Informe seu e-mail'
              : (!isEmailValid(emailController.text)
                  ? 'E-mail inválido'
                  : null);
      // Validação de CPF (opcional)
      if (cpfController.text.isNotEmpty) {
        final cpfLimpo = cpfController.text.replaceAll(RegExp(r'[^0-9]'), '');
        if (cpfLimpo.length < 11) {
          _cpfErro = 'CPF deve ter 11 dígitos';
        } else {
          _cpfErro = null;
        }
      } else {
        _cpfErro = null;
      }

      // Validação de Telefone (opcional)
      if (telefoneController.text.isNotEmpty) {
        final telefoneLimpo = telefoneController.text.replaceAll(
          RegExp(r'[^0-9]'),
          '',
        );
        if (telefoneLimpo.length < 10 || telefoneLimpo.length > 11) {
          _telefoneErro = 'Telefone deve ter 10 ou 11 dígitos';
        } else {
          _telefoneErro = null;
        }
      } else {
        _telefoneErro = null;
      }

      _senhaErro =
          senhaController.text.isEmpty
              ? 'Informe a senha'
              : (senhaController.text.length < 6 ||
                      senhaController.text.length > 20
                  ? 'Senha deve ter entre 6 e 20 caracteres'
                  : null);

      // Validação de CEP
      if (cepController.text.isEmpty) {
        _cepErro = 'Informe o CEP';
      } else {
        final cepLimpo = cepController.text.replaceAll(RegExp(r'[^0-9]'), '');
        if (cepLimpo.length < 8) {
          _cepErro = 'CEP deve ter 8 dígitos';
        } else if (!_cepValido) {
          _cepErro = 'CEP inválido ou não encontrado';
        }
      }
      _estadoErro = estadoController.text.isEmpty ? 'Informe o Estado' : null;
      _cidadeErro = cidadeController.text.isEmpty ? 'Informe a Cidade' : null;
      _bairroErro = bairroController.text.isEmpty ? 'Informe o Bairro' : null;
      _logradouroErro =
          logradouroController.text.isEmpty ? 'Informe o Logradouro' : null;
      _numeroErro = numeroController.text.isEmpty ? 'Informe o Número' : null;
    });

    if (_nomeErro != null ||
        _emailErro != null ||
        _cpfErro != null ||
        _telefoneErro != null ||
        _senhaErro != null ||
        _cepErro != null ||
        _estadoErro != null ||
        _cidadeErro != null ||
        _bairroErro != null ||
        _logradouroErro != null ||
        _numeroErro != null) {
      return;
    }

    setState(() => _carregando = true);

    try {
      final userData = {
        'nome': nomeController.text.trim(), // Nome limpo (sem espaços extras)
        'email': emailController.text.trim(), // Email limpo
        'rawPassword': senhaController.text, // Senha como digitada
        'cpf':
            cpfController.text.trim().isEmpty
                ? null
                : removeCpfFormat(cpfController.text), // CPF opcional
        'telefone':
            telefoneController.text.trim().isEmpty
                ? null
                : removePhoneFormat(
                  telefoneController.text,
                ), // TELEFONE opcional
        'ativo': true, // Usuário ativo por padrão
        'cep': removeCepFormat(
          cepController.text,
        ), // CEP DESFORMATADO (sem traço)
        'estado': estadoController.text.trim(), // Estado limpo
        'cidade': cidadeController.text.trim(), // Cidade limpa
        'bairro': bairroController.text.trim(), // Bairro limpo
        'logradouro': logradouroController.text.trim(), // Logradouro limpo
        'numero': numeroController.text.trim(), // Número limpo
        'complemento':
            complementoController.text.trim().isEmpty
                ? null // Se vazio, envia null
                : complementoController.text
                    .trim(), // Senão envia o texto limpo
      };

      final erro = await AuthService.registerUser(
        userData,
      ); // Chama o service para cadastrar

      if (erro == null) {
        // Se não houve erro (cadastro deu certo)
        if (mounted) {
          // Verifica se o widget ainda está na tela
          await showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder:
                (_) => CustomPopup(
                  title: "Sucesso!",
                  message: "Cadastro realizado com sucesso!",
                  type: PopupType.success,
                  onConfirm: () {
                    Navigator.of(context).pop();
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                ),
          );
        }
      } else {
        // Se houve erro
        if (mounted) {
          // Verifica se o widget ainda está na tela
          await showDialog<void>(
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
    } finally {
      // Sempre executa, mesmo se der erro
      if (mounted) {
        // Verifica se o widget ainda está na tela
        setState(() => _carregando = false); // Para o loading
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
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

    return Scaffold(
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
              const SizedBox(height: 24),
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
              const SizedBox(height: 24),

              // PRIMEIRA CAIXA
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
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        text: 'Nome completo',
                        style: labelStyle,
                        children: const [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: SizedBox(
                        width: 400,
                        child: TextField(
                          controller: nomeController,
                          style: inputStyle,
                          decoration: fieldDecoration(
                            'Digite seu nome',
                            erro: _nomeErro,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: fieldSpacing),
                    RichText(
                      text: TextSpan(
                        text: 'E-mail',
                        style: labelStyle,
                        children: const [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: SizedBox(
                        width: 400,
                        child: TextField(
                          controller: emailController,
                          style: inputStyle,
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (value) {
                            if (value.contains('@') && value.contains('.')) {
                              _validarEmail();
                            } else {
                              setState(() => _emailErro = null);
                            }
                          },
                          decoration: fieldDecoration(
                            'Digite seu email',
                            erro: _emailErro,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: fieldSpacing),
                    Text('Telefone', style: labelStyle),
                    const SizedBox(height: 8),
                    Center(
                      child: SizedBox(
                        width: 400,
                        child: TextField(
                          controller: telefoneController,
                          style: inputStyle,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [TelefoneInputFormatter()],
                          decoration: fieldDecoration(
                            '(00) 00000-0000',
                            erro: _telefoneErro,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: fieldSpacing),
                    Text('CPF', style: labelStyle),
                    const SizedBox(height: 8),
                    Center(
                      child: SizedBox(
                        width: 400,
                        child: TextField(
                          controller: cpfController,
                          style: inputStyle,
                          keyboardType: TextInputType.number,
                          inputFormatters: [CpfInputFormatter()],
                          onChanged: (value) {
                            final cpfLimpo = value.replaceAll(
                              RegExp(r'[^0-9]'),
                              '',
                            );
                            if (cpfLimpo.length >= 11) {
                              _validarCpf();
                            } else if (cpfLimpo.isNotEmpty) {
                              setState(
                                () => _cpfErro = 'CPF deve ter 11 dígitos',
                              );
                            } else {
                              setState(() => _cpfErro = null);
                            }
                          },
                          decoration: fieldDecoration(
                            '___.___.___-__',
                            erro: _cpfErro,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: fieldSpacing),
                    RichText(
                      text: TextSpan(
                        text: 'Senha',
                        style: labelStyle,
                        children: const [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: SizedBox(
                        width: 400,
                        child: SenhaFormField(
                          controller: senhaController,
                          erro: _senhaErro,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              // SEGUNDA CAIXA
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
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        text: 'CEP',
                        style: labelStyle,
                        children: const [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: SizedBox(
                        width: 400,
                        child: TextField(
                          controller: cepController,
                          style: inputStyle,
                          keyboardType: TextInputType.number,
                          inputFormatters: [CepInputFormatter()],
                          onChanged: (value) {
                            final cepLimpo = value.replaceAll(
                              RegExp(r'[^0-9]'),
                              '',
                            );
                            if (cepLimpo.length >= 8) {
                              _buscarCep();
                            } else if (cepLimpo.isNotEmpty) {
                              setState(() {
                                _cepErro = 'CEP deve ter 8 dígitos';
                                _cepValido = false;
                              });
                            } else {
                              setState(() {
                                _cepErro = null;
                                _cepValido = false;
                              });
                            }
                          },
                          decoration: fieldDecoration(
                            '00000-000',
                            erro: _cepErro,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: fieldSpacing),
                    RichText(
                      text: TextSpan(
                        text: 'Estado',
                        style: labelStyle,
                        children: const [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: SizedBox(
                        width: 400,
                        child: TextField(
                          controller: estadoController,
                          style: inputStyle,
                          decoration: fieldDecoration(
                            'Digite seu estado',
                            erro: _estadoErro,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: fieldSpacing),
                    RichText(
                      text: TextSpan(
                        text: 'Cidade',
                        style: labelStyle,
                        children: const [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: SizedBox(
                        width: 400,
                        child: TextField(
                          controller: cidadeController,
                          style: inputStyle,
                          decoration: fieldDecoration(
                            'Digite sua cidade',
                            erro: _cidadeErro,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: fieldSpacing),
                    RichText(
                      text: TextSpan(
                        text: 'Bairro',
                        style: labelStyle,
                        children: const [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: SizedBox(
                        width: 400,
                        child: TextField(
                          controller: bairroController,
                          style: inputStyle,
                          decoration: fieldDecoration(
                            'Digite seu bairro',
                            erro: _bairroErro,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: fieldSpacing),
                    RichText(
                      text: TextSpan(
                        text: 'Logradouro',
                        style: labelStyle,
                        children: const [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: SizedBox(
                        width: 400,
                        child: TextField(
                          controller: logradouroController,
                          style: inputStyle,
                          decoration: fieldDecoration(
                            'Digite o logradouro',
                            erro: _logradouroErro,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: fieldSpacing),
                    RichText(
                      text: TextSpan(
                        text: 'Número',
                        style: labelStyle,
                        children: const [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: SizedBox(
                        width: 400,
                        child: TextField(
                          controller: numeroController,
                          style: inputStyle,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: fieldDecoration(
                            'Digite o número',
                            erro: _numeroErro,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: fieldSpacing),
                    Text('Complemento', style: labelStyle),
                    const SizedBox(height: 8),
                    Center(
                      child: SizedBox(
                        width: 400,
                        child: TextField(
                          controller: complementoController,
                          style: inputStyle,
                          decoration: fieldDecoration('Digite o complemento'),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Botão CADASTRAR
              Center(
                child: SizedBox(
                  width: buttonWidth,
                  height: 48,
                  child: ElevatedButton(
                    onPressed:
                        _carregando
                            ? null
                            : _cadastrarUsuario, // Desabilita botão durante loading
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.vermelhoEscuro1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                    child:
                        _carregando
                            ? const SizedBox(
                              // Se carregando, mostra loading
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white, // Loading branco
                                strokeWidth: 2,
                              ),
                            )
                            : const Text(
                              // Senão mostra o texto do botão
                              'CADASTRAR',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 20,
                                height: 1.2,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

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
