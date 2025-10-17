import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/services/validation_service.dart';
import 'package:app_doapego/utils/unformat.dart';
import 'package:app_doapego/utils/custom_bottom_navbar.dart';
import 'package:app_doapego/widgets/custom_popup.dart';
import 'package:app_doapego/services/authservice.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show Uint8List, kIsWeb;
import '../config.dart';


class EditarPerfilPage extends StatefulWidget {
  final int id;
  final String nome;
  final String email;
  final String senha;
  final String telefone;
   final String fotoPerfil;
  final String cpf;
  final bool ativo;
  final String cep;
  final String estado;
  final String cidade;
  final String bairro;
  final String numero;
  final String logradouro;
  final String complemento;
  final String latitude;
  final String longitude;

  const EditarPerfilPage({
  super.key,
  this.id = 0, // valor padrão
  this.nome = '',
  this.email = '',
  this.senha = '',
  this.telefone = '',
  this.fotoPerfil = '',
  this.cpf = '',
  this.ativo = true,
  this.cep = '',
  this.estado = '',
  this.cidade = '',
  this.bairro = '',
  this.numero = '',
  this.logradouro = '',
  this.complemento = '',
  this.latitude = '',
  this.longitude = '',
});

  @override
  State<EditarPerfilPage> createState() => _EditarPerfilPageState();
}

// Formatter para CEP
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

// Formatter para Telefone
class TelefoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 11) digits = digits.substring(0, 11);

    String formatted = '';
    if (digits.length >= 2) {
      formatted = '(' + digits.substring(0, 2) + ')';
      if (digits.length > 2) {
        if (digits.length <= 6) {
          formatted += ' ' + digits.substring(2);
        } else if (digits.length <= 10) {
          formatted += ' ' + digits.substring(2, 6) + '-' + digits.substring(6);
        } else {
          formatted += ' ' + digits.substring(2, 7) + '-' + digits.substring(7);
        }
      }
    } else {
      formatted = digits;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

// Formatter para CPF
class CpfInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 11) digits = digits.substring(0, 11);

    String formatted = digits;
    if (digits.length > 3) {
      formatted = digits.substring(0, 3) + '.' + digits.substring(3);
    }
    if (digits.length > 6) {
      formatted =
          digits.substring(0, 3) +
          '.' +
          digits.substring(3, 6) +
          '.' +
          digits.substring(6);
    }
    if (digits.length > 9) {
      formatted =
          digits.substring(0, 3) +
          '.' +
          digits.substring(3, 6) +
          '.' +
          digits.substring(6, 9) +
          '-' +
          digits.substring(9);
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}



class _EditarPerfilPageState extends State<EditarPerfilPage> {
  int _selectedIndex = 2; // Perfil
  bool _isLoading = false;

 final _idController = TextEditingController();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _cpfController = TextEditingController();
  final _logradouroController = TextEditingController();
  final _enderecoController = TextEditingController();
  final _numeroController = TextEditingController();
  final _cepController = TextEditingController();
  final _bairroController = TextEditingController();
  final _cidadeController = TextEditingController();
  final _estadoController = TextEditingController();
  final _complementoController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

  String? _nomeErro,
      _emailErro,
      _senhaErro,
      _telefoneErro,
      _cepErro,
      _cpfErro,
      _logradouroErro,
      _numeroErro,
      _bairroErro,
      _cidadeErro,
      _estadoErro;

  bool _emailCampoFocado = false;
  bool _senhaVisivel = false;
  bool _removerFoto = false;
  Uint8List? _fotoPerfil;

  Future<void> _buscarCep() async {
    if (_cepController.text.length < 9) return;

    final endereco = await ValidationService.buscarCep(_cepController.text);
    if (endereco != null) {
      setState(() {
        _estadoController.text = endereco['estado']!;
        _cidadeController.text = endereco['cidade']!;
        _bairroController.text = endereco['bairro']!;
        _enderecoController.text = endereco['logradouro']!;
        _cepErro = null;
      });
    } else {
      setState(() => _cepErro = 'CEP não encontrado');
    }
  }

  @override
  void initState() {
    super.initState();
    
    print('🔍 DEBUG - Dados recebidos:');
    print('Nome: ${widget.nome}');
    print('Email: ${widget.email}');
    print('Senha: ${widget.senha}');
    print('Senha é null? ${widget.senha == null}');
    print('Senha é empty? ${widget.senha?.isEmpty ?? true}');
    print('Senha type: ${widget.senha.runtimeType}');
    print('Senha length: ${widget.senha?.length ?? 0}');
    
    _nomeController.text = widget.nome;
    _emailController.text = widget.email;
    _senhaController.text = '';
    _telefoneController.text = TelefoneInputFormatter()
    .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: widget.telefone))
    .text;

    _cpfController.text = CpfInputFormatter()
    .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: widget.cpf))
    .text;
    
    _cepController.text = CepInputFormatter()
    .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: widget.cep))
    .text;
    
    _estadoController.text = widget.estado;
    _cidadeController.text = widget.cidade;
    _bairroController.text = widget.bairro;
    _numeroController.text = widget.numero;
    _enderecoController.text = widget.logradouro;
    _complementoController.text = widget.complemento;

    _emailController.addListener(() {
      if (_emailCampoFocado) _validarEmail();
    });
  }



  Future<void> _selecionarFotoPerfil() async {
    final ImagePicker picker = ImagePicker();
    final XFile? imagem = await picker.pickImage(source: ImageSource.gallery);
    if (imagem != null) {
      if (kIsWeb) {
        final bytes = await imagem.readAsBytes();
        setState(() {
          _fotoPerfil = bytes;
        });
      } else {
        setState(() {
          _fotoPerfil = File(imagem.path).readAsBytesSync();
        });
      }
    }
  }

  void _validarEmail() {
    final email = _emailController.text.trim();
    final regex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");
    setState(() {
      _emailErro =
          email.isNotEmpty && !regex.hasMatch(email) ? "Email inválido" : null;
    });
  }

  void _validarTelefone() {
    String digitos = _telefoneController.text.replaceAll(RegExp(r'\D'), '');
    if (digitos.startsWith('55') && digitos.length > 10)
      digitos = digitos.substring(2);

    if (digitos.isNotEmpty) { 
      if (digitos.length < 10 || digitos.length > 11)
        _telefoneErro = "Número inválido";
      else
        _telefoneErro = null;
    } else {
      _telefoneErro = null; 
    }
}


  void _validarCep() {
    String cep = _cepController.text.replaceAll(RegExp(r'\D'), '');
    if (cep.isEmpty)
      _cepErro = "Campo obrigatório.";
    else if (cep.length != 8)
      _cepErro = "CEP inválido";
    else {
      _cepErro = null;
      _cepController.text = cep.substring(0, 5) + '-' + cep.substring(5);
    }
  }

  void _validarCpf() {
    String cpf = _cpfController.text.replaceAll(RegExp(r'\D'), '');
    if (cpf.isEmpty) {
      _cpfErro = "Campo obrigatório.";
      return;
    }
    
    if (!_validarCpfLocal(cpf)) {
      _cpfErro = "CPF inválido";
      return;
    }
    
    _cpfErro = null;
  }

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

  void _validarCamposObrigatorios() {
    _logradouroErro =
        _enderecoController.text.trim().isEmpty ? "Campo obrigatório" : null;
    _numeroErro =
        _numeroController.text.trim().isEmpty
            ? "Campo obrigatório"
            : (RegExp(r'^\d+$').hasMatch(_numeroController.text.trim())
                ? null
                : "Número inválido");
    _bairroErro =
        _bairroController.text.trim().isEmpty ? "Campo obrigatório" : null;
    _cidadeErro =
        _cidadeController.text.trim().isEmpty ? "Campo obrigatório" : null;
    _estadoErro =
        _estadoController.text.trim().isEmpty ? "Campo obrigatório" : null;
  }

  Future<void> _onSalvarPressed() async {
    setState(() {
      _isLoading = true;
      _emailCampoFocado = true;
      _nomeErro = null;
      _emailErro = null;
      _senhaErro = null;
      _telefoneErro = null;
      _cepErro = null;
      _cpfErro = null;
      _logradouroErro = null;
      _numeroErro = null;
      _bairroErro = null;
      _cidadeErro = null;
      _estadoErro = null;
    });

    if (_nomeController.text.trim().isEmpty) _nomeErro = "Campo obrigatório.";
    if (_emailController.text.trim().isEmpty)
      _emailErro = "Campo obrigatório.";
    else
      _validarEmail();

    _validarTelefone();
    _validarCep();
    _validarCpf();
    _validarCamposObrigatorios();



    if (_nomeErro != null ||
        _emailErro != null ||
        _senhaErro != null ||
        _telefoneErro != null ||
        _cepErro != null ||
        _cpfErro != null ||
        _logradouroErro != null ||
        _numeroErro != null ||
        _bairroErro != null ||
        _cidadeErro != null ||
        _estadoErro != null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final userId = await AuthService.getUserId();
      final token = await AuthService.getToken();
      
      var request = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/usuarios/$userId'),
      );
      
      request.headers['Authorization'] = 'Bearer $token';
      
      request.fields['nome'] = _nomeController.text.trim();
      request.fields['email'] = _emailController.text.trim();
      if (_senhaController.text.trim().isNotEmpty) {
        request.fields['senha'] = _senhaController.text.trim();
      }
      request.fields['telefone'] = _telefoneController.text.replaceAll(RegExp(r'\D'), '');
      request.fields['cpf'] = _cpfController.text.replaceAll(RegExp(r'\D'), '');
      request.fields['ativo'] = widget.ativo.toString();
      request.fields['cep'] = _cepController.text.replaceAll(RegExp(r'\D'), '');
      request.fields['estado'] = _estadoController.text.trim();
      request.fields['cidade'] = _cidadeController.text.trim();
      request.fields['bairro'] = _bairroController.text.trim();
      request.fields['numero'] = _numeroController.text.trim();
      request.fields['logradouro'] = _enderecoController.text.trim();
      request.fields['complemento'] = _complementoController.text.trim();
      request.fields['removerFoto'] = _removerFoto.toString();


    if (_fotoPerfil != null) {
  request.files.add(http.MultipartFile.fromBytes(
    'fotoPerfil',
    _fotoPerfil!,
    filename: 'profile.jpg',
  ));
}

request.fields['removerFoto'] = _removerFoto.toString();

      
      if (_fotoPerfil != null) {
        print('📸 Enviando foto de ${_fotoPerfil!.length} bytes');
        request.files.add(http.MultipartFile.fromBytes(
          'fotoPerfil',
          _fotoPerfil!,
          filename: 'profile.jpg',
        ));
      } else {
        print('❌ Nenhuma foto selecionada');
      }
      
      print('📤 Enviando dados: ${request.fields}');
      print('📤 Arquivos: ${request.files.length}');
      
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      
      print('📥 Status: ${response.statusCode}');
      print('📥 Response: $responseBody');
      
      setState(() => _isLoading = false);
      
      if (response.statusCode == 200) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => CustomPopup(
            title: "Sucesso!",
            message: "Perfil atualizado com sucesso.",
            type: PopupType.success,
            onConfirm: () {
              Navigator.of(context).pop();
              Navigator.pop(context, true);
            },
          ),
        );
      } else {
        // Verifica se é erro de CPF duplicado ou email duplicado
        final cpfAtual = _cpfController.text.replaceAll(RegExp(r'\D'), '');
        final cpfOriginal = widget.cpf.replaceAll(RegExp(r'\D'), '');
        final emailAtual = _emailController.text.trim();
        final emailOriginal = widget.email.trim();
        
        if (response.statusCode == 500) {
          if (cpfAtual != cpfOriginal) {
            setState(() {
              _cpfErro = 'CPF em uso';
            });
          } else if (emailAtual != emailOriginal) {
            setState(() {
              _emailErro = 'Email em uso';
            });
          }
        } else {
          await showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (_) => CustomPopup(
              title: "Erro!",
              message: "Erro ao atualizar perfil. Tente novamente.",
              type: PopupType.error,
              onConfirm: () => Navigator.of(context).pop(),
            ),
          );
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => CustomPopup(
          title: "Erro!",
          message: "Erro de conexão. Tente novamente.",
          type: PopupType.error,
          onConfirm: () => Navigator.of(context).pop(),
        ),
      );
    }
  }

  InputDecoration inputDecoration(String label, {String? erro}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.cinzaEscuro,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.verdeEscuro1, width: 2),
      ),
      errorText: erro,
      errorMaxLines: 2,
      errorStyle: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.vermelhoEscuro1,
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.vermelhoEscuro1,
          width: 2,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: AppColors.vermelhoEscuro1,
          width: 2,
        ),
      ),
    );
  }

  Widget buildCampo(
    TextEditingController controller,
    String label, {
    String? erro,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      cursorColor: AppColors.verdeEscuro1,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: inputDecoration(label, erro: erro),
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 16,
        color: AppColors.cinzaEscuro2,
      ),
    );
  }

  Widget buildCampoComBorda(
    TextEditingController controller,
    String label, {
    bool temErro = false,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return TextField(
      controller: controller,
      cursorColor: AppColors.verdeEscuro1,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.cinzaEscuro,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: temErro ? AppColors.vermelhoEscuro1 : Colors.grey.shade300,
            width: temErro ? 2 : 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: temErro ? AppColors.vermelhoEscuro1 : AppColors.verdeEscuro1,
            width: 2,
          ),
        ),
      ),
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 16,
        color: AppColors.cinzaEscuro2,
      ),
    );
  }

  Widget buildCampoSenha() {
    return TextField(
      controller: _senhaController,
      cursorColor: AppColors.verdeEscuro1,
      obscureText: !_senhaVisivel,
      decoration: InputDecoration(
        labelText: "Senha",
        hintText: "Deixe vazio para manter",
        hintStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 16,
          color: Colors.grey.shade500,
        ),
        labelStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.cinzaEscuro,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.always,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.verdeEscuro1, width: 2),
        ),
        suffixIcon: IconButton(
          icon: Icon(
            _senhaVisivel ? Icons.visibility : Icons.visibility_off,
            color: AppColors.cinzaEscuro,
          ),
          onPressed: () {
            setState(() {
              _senhaVisivel = !_senhaVisivel;
            });
          },
        ),
        errorText: _senhaErro,
        errorMaxLines: 2,
        errorStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.vermelhoEscuro1,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.vermelhoEscuro1,
            width: 2,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.vermelhoEscuro1,
            width: 2,
          ),
        ),
      ),
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 16,
        color: AppColors.cinzaEscuro2,
      ),
    );
  }

  Widget buildEstadoCidade() {
    bool temErroEstado = _estadoErro != null;
    bool temErroCidade = _cidadeErro != null;
    String? erroCompartilhado;

    if (temErroEstado && temErroCidade) {
      erroCompartilhado = "Campos obrigatórios.";
    } else if (temErroEstado || temErroCidade) {
      erroCompartilhado = "Campo obrigatório.";
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: buildCampoComBorda(
                _estadoController,
                "Estado",
                temErro: temErroEstado,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: buildCampoComBorda(
                _cidadeController,
                "Cidade",
                temErro: temErroCidade,
              ),
            ),
          ],
        ),
        if (erroCompartilhado != null)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 6),
            child: Text(
              erroCompartilhado,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.vermelhoEscuro1,
              ),
            ),
          ),
      ],
    );
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/home');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/minhasdoacoes');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/meuperfil');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final larguraTela = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    child: IconButton(
                      iconSize: 32,
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.cinzaEscuro,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  Center(
                    child: Text(
                      "Editar Perfil",
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w700,
                        fontSize: larguraTela < 360 ? 24 : 32,
                        color: AppColors.verdeEscuro1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ScrollConfiguration(
              behavior: NoGlowScrollBehavior(),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 32),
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
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                        Stack(
  children: [
    GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          builder: (context) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Foto do Perfil",
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.cinzaEscuro,
                        ),
                      ),
                      const SizedBox(height: 20),
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);
                          _selecionarFotoPerfil();
                          setState(() => _removerFoto = false);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.verdeEscuro1.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.photo_library_outlined,
                                  color: AppColors.verdeEscuro1,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  "Escolher nova foto",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.cinzaEscuro,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.grey.shade400,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_fotoPerfil != null || widget.fotoPerfil.isNotEmpty) ...{
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: () {
                            Navigator.pop(context);
                            showDialog(
                              context: context,
                              builder: (BuildContext dialogContext) => CustomPopup(
                                title: "Confirmar remoção",
                                message: "Tem certeza que deseja remover a foto do perfil?",
                                type: PopupType.warning,
                                onConfirm: () {
                                  Navigator.of(dialogContext).pop();
                                  setState(() {
                                    _fotoPerfil = null;
                                    _removerFoto = true;
                                  });
                                },
                                onCancel: () => Navigator.of(dialogContext).pop(),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.vermelhoEscuro1.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.delete_outline,
                                    color: AppColors.vermelhoEscuro1,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    "Remover foto atual",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.vermelhoEscuro1,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.grey.shade400,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      },
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.close,
                                  color: Colors.grey.shade600,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  "Cancelar",
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios,
                                color: Colors.grey.shade400,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
      child: CircleAvatar(
        radius: 60,
        backgroundColor: Colors.grey.shade300,
        backgroundImage: _fotoPerfil != null
            ? MemoryImage(_fotoPerfil!)
            : (widget.fotoPerfil.isNotEmpty && !_removerFoto)
                ? NetworkImage(widget.fotoPerfil) as ImageProvider
                : null,
        child: (_fotoPerfil == null &&
                (widget.fotoPerfil.isEmpty || _removerFoto))
            ? const Icon(Icons.person, size: 60, color: Colors.grey)
            : null,
      ),
    ),
    Positioned(
      bottom: 0,
      right: 0,
      child: GestureDetector(
        onTap: () {
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            builder: (context) {
              return Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "Foto do Perfil",
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.cinzaEscuro,
                          ),
                        ),
                        const SizedBox(height: 20),
                        InkWell(
                          onTap: () {
                            Navigator.pop(context);
                            _selecionarFotoPerfil();
                            setState(() => _removerFoto = false);
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.verdeEscuro1.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.photo_library_outlined,
                                    color: AppColors.verdeEscuro1,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    "Escolher nova foto",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.cinzaEscuro,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.grey.shade400,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_fotoPerfil != null || widget.fotoPerfil.isNotEmpty) ...{
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: () {
                              Navigator.pop(context);
                              showDialog(
                                context: context,
                                builder: (BuildContext dialogContext) => CustomPopup(
                                  title: "Confirmar remoção",
                                  message: "Tem certeza que deseja remover a foto do perfil?",
                                  type: PopupType.warning,
                                  onConfirm: () {
                                    Navigator.of(dialogContext).pop();
                                    setState(() {
                                      _fotoPerfil = null;
                                      _removerFoto = true;
                                    });
                                  },
                                  onCancel: () => Navigator.of(dialogContext).pop(),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: AppColors.vermelhoEscuro1.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.delete_outline,
                                      color: AppColors.vermelhoEscuro1,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      "Remover foto atual",
                                      style: TextStyle(
                                        fontFamily: 'Poppins',
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.vermelhoEscuro1,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.arrow_forward_ios,
                                    color: Colors.grey.shade400,
                                    size: 16,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        },
                        const SizedBox(height: 12),
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.close,
                                    color: Colors.grey.shade600,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    "Cancelar",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.grey.shade400,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.verdeEscuro1,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: const Icon(
            Icons.edit,
            color: Colors.white,
            size: 18,
          ),
        ),
      ),
    ),
  ],
),

                          const SizedBox(height: 24),
                          buildCampo(
                            _nomeController,
                            "Nome completo",
                            erro: _nomeErro,
                          ),
                          const SizedBox(height: 18),
                          buildCampo(
                            _emailController,
                            "E-mail",
                            erro: _emailErro,
                          ),
                          const SizedBox(height: 18),
                          Container(
                            child: buildCampoSenha(),
                          ),
                          const SizedBox(height: 18),
                          buildCampo(
                            _telefoneController,
                            "Telefone",
                            erro: _telefoneErro,
                            keyboardType: TextInputType.number,
                            inputFormatters: [TelefoneInputFormatter()],
                          ),
                          const SizedBox(height: 18),
                          buildCampo(
                            _cpfController,
                            "CPF",
                            erro: _cpfErro,
                            keyboardType: TextInputType.number,
                            inputFormatters: [CpfInputFormatter()],
                          ),
                          Padding(
  padding: const EdgeInsets.only(top: 18.0),
  child: Center(
    child: SizedBox(
      width: 400,
      child: TextField(
        controller: _cepController,
        keyboardType: TextInputType.number,
        inputFormatters: [CepInputFormatter()],
        onChanged: (value) {
          if (value.length == 9) _buscarCep();
        },
        decoration: inputDecoration("CEP", erro: _cepErro),
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 16,
          color: AppColors.cinzaEscuro2,
        ),
      ),
    ),
  ),
),
                          const SizedBox(height: 18),
                          buildEstadoCidade(),
                          const SizedBox(height: 18),
                          buildCampo(
                            _bairroController,
                            "Bairro",
                            erro: _bairroErro,
                          ),
                          const SizedBox(height: 18),
                          buildCampo(
                            _enderecoController,
                            "Logradouro",
                            erro: _logradouroErro,
                          ),
                          const SizedBox(height: 18),
                          buildCampo(
                            _numeroController,
                            "Número",
                            erro: _numeroErro,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          ),
                          const SizedBox(height: 18),
                          buildCampo(_complementoController, "Complemento"),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: larguraTela * 0.4,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _onSalvarPressed,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.vermelhoEscuro1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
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
                                : const Text(
                                  'SALVAR',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}

class NoGlowScrollBehavior extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
