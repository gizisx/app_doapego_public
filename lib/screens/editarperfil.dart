import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show Uint8List, kIsWeb;

class EditarPerfilPage extends StatefulWidget {
  final String nome;
  final String email;
  final String telefone;
  final String cpf;
  final String endereco;

  EditarPerfilPage({
    Key? key,
    required this.nome,
    required this.email,
    required this.telefone,
    required this.cpf,
    required this.endereco,
  }) : super(key: key);

  @override
  State<EditarPerfilPage> createState() => _EditarPerfilPageState();
}

class _EditarPerfilPageState extends State<EditarPerfilPage> {
  int _selectedIndex = 2;
  bool _isLoading = false;

  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _telefoneController = TextEditingController();
  final _cpfController = TextEditingController();
  final _enderecoController = TextEditingController();
  final _numeroController = TextEditingController();
  final _cepController = TextEditingController();
  final _bairroController = TextEditingController();
  final _cidadeController = TextEditingController();
  final _estadoController = TextEditingController();
  final _complementoController = TextEditingController();

  String? _nomeErro,
      _emailErro,
      _telefoneErro,
      _cepErro,
      _cpfErro,
      _logradouroErro,
      _numeroErro,
      _bairroErro,
      _cidadeErro,
      _estadoErro;

  bool _emailCampoFocado = false;

  Uint8List? _imagemPerfil;

  @override
  void initState() {
    super.initState();
    _nomeController.text = widget.nome;
    _emailController.text = widget.email;
    _telefoneController.text = widget.telefone;
    _cpfController.text = widget.cpf;
    _enderecoController.text = widget.endereco;

    _emailController.addListener(() {
      if (_emailCampoFocado) _validarEmail();
    });
  }

  Future<void> _selecionarImagemPerfil() async {
    final ImagePicker picker = ImagePicker();
    final XFile? imagem = await picker.pickImage(source: ImageSource.gallery);
    if (imagem != null) {
      if (kIsWeb) {
        final bytes = await imagem.readAsBytes();
        setState(() {
          _imagemPerfil = bytes;
        });
      } else {
        setState(() {
          _imagemPerfil = File(imagem.path).readAsBytesSync();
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

    if (digitos.isEmpty)
      _telefoneErro = "Por favor, insira o telefone.";
    else if (digitos.length < 10 || digitos.length > 11)
      _telefoneErro = "Número inválido";
    else {
      _telefoneErro = null;
      String ddd = digitos.substring(0, 2);
      String numero = digitos.substring(2);
      String parte1 =
          numero.length == 9 ? numero.substring(0, 5) : numero.substring(0, 4);
      String parte2 =
          numero.length == 9 ? numero.substring(5) : numero.substring(4);
      _telefoneController.text = '+55 ($ddd) $parte1-$parte2';
    }
  }

  void _validarCep() {
    String cep = _cepController.text.replaceAll(RegExp(r'\D'), '');
    if (cep.isEmpty)
      _cepErro = "Por favor, insira o CEP.";
    else if (cep.length != 8)
      _cepErro = "CEP inválido";
    else {
      _cepErro = null;
      _cepController.text = cep.substring(0, 5) + '-' + cep.substring(5);
    }
  }

  void _validarCpf() {
    String cpf = _cpfController.text.replaceAll(RegExp(r'\D'), '');
    if (cpf.isEmpty)
      _cpfErro = "Por favor, insira o CPF.";
    else if (cpf.length != 11)
      _cpfErro = "CPF inválido";
    else {
      _cpfErro = null;
      _cpfController.text =
          '${cpf.substring(0, 3)}.${cpf.substring(3, 6)}.${cpf.substring(6, 9)}-${cpf.substring(9)}';
    }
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
      _telefoneErro = null;
      _cepErro = null;
      _cpfErro = null;
      _logradouroErro = null;
      _numeroErro = null;
      _bairroErro = null;
      _cidadeErro = null;
      _estadoErro = null;
    });

    if (_nomeController.text.trim().isEmpty)
      _nomeErro = "Por favor, insira o nome.";
    if (_emailController.text.trim().isEmpty)
      _emailErro = "Por favor, insira o email.";
    else
      _validarEmail();

    _validarTelefone();
    _validarCep();
    _validarCpf();
    _validarCamposObrigatorios();

    if (_nomeErro != null ||
        _emailErro != null ||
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

    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isLoading = false);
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
        color: AppColors.cinzaEscuro,
      ),
    );
  }

  void _onItemTapped(int index) {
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
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 104,
        leadingWidth: 88,
        leading: IconButton(
          iconSize: 32,
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.verdeEscuro1,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Editar Perfil",
          style: TextStyle(
            fontFamily: "Poppins",
            fontWeight: FontWeight.w700,
            fontSize: 28,
            color: AppColors.verdeEscuro1,
          ),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: NoGlowScrollBehavior(),
        child: SafeArea(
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
                      // Avatar com seleção de foto
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.grey.shade200,
                            backgroundImage:
                                _imagemPerfil != null
                                    ? MemoryImage(_imagemPerfil!)
                                    : const AssetImage(
                                          "assets/images/avatar.png",
                                        )
                                        as ImageProvider,
                          ),
                          GestureDetector(
                            onTap: _selecionarImagemPerfil,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.verdeEscuro1,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              padding: const EdgeInsets.all(6),
                              child: const Icon(
                                Icons.edit,
                                size: 20,
                                color: Colors.white,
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
                      buildCampo(_emailController, "Email", erro: _emailErro),
                      const SizedBox(height: 18),
                      buildCampo(
                        _telefoneController,
                        "Telefone",
                        erro: _telefoneErro,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                      ),
                      const SizedBox(height: 18),
                      buildCampo(_cpfController, "CPF", erro: _cpfErro),
                      const SizedBox(height: 18),
                      buildCampo(
                        _enderecoController,
                        "Logradouro",
                        erro: _logradouroErro,
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: buildCampo(
                              _numeroController,
                              "Número",
                              erro: _numeroErro,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: buildCampo(
                              _cepController,
                              "CEP",
                              erro: _cepErro,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      buildCampo(
                        _bairroController,
                        "Bairro",
                        erro: _bairroErro,
                      ),
                      const SizedBox(height: 18),
                      buildCampo(
                        _cidadeController,
                        "Cidade",
                        erro: _cidadeErro,
                      ),
                      const SizedBox(height: 18),
                      buildCampo(
                        _estadoController,
                        "Estado",
                        erro: _estadoErro,
                      ),
                      const SizedBox(height: 18),
                      buildCampo(_complementoController, "Complemento"),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.4),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                      BoxShadow(
                        color: AppColors.cinzaEscuro2.withOpacity(0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed:
                        () => Navigator.pushNamed(context, '/alterarsenha'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.cinzaEscuro,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        vertical: 24,
                        horizontal: 24,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.vpn_key,
                          color: AppColors.vermelhoEscuro1,
                          size: 24,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Alterar senha',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: AppColors.cinzaEscuro,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: larguraTela * 0.6,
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
      bottomNavigationBar: Container(
        height: 72,
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 1,
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.cinzaEscuro,
          unselectedItemColor: Colors.grey,
          elevation: 0,
          selectedFontSize: 16,
          unselectedFontSize: 14,
          iconSize: 32,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              label: 'Início',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.volunteer_activism_outlined),
              label: 'Doações',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Perfil',
            ),
          ],
        ),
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
