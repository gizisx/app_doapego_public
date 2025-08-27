import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';

class EditarPerfilPage extends StatefulWidget {
  final String nome;
  final String email;
  final String telefone;
  final String cpf;
  final String endereco;

  const EditarPerfilPage({
    super.key,
    required this.nome,
    required this.email,
    required this.telefone,
    required this.cpf,
    required this.endereco,
  });

  @override
  State<EditarPerfilPage> createState() => _EditarPerfilPageState();
}

class _EditarPerfilPageState extends State<EditarPerfilPage> {
  int _selectedIndex = 2;
  bool _isLoading = false;

  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _telefoneController = TextEditingController();
  final TextEditingController _cpfController = TextEditingController();
  final TextEditingController _enderecoController = TextEditingController();
  final TextEditingController _numeroController = TextEditingController();
  final TextEditingController _cepController = TextEditingController();
  final TextEditingController _bairroController = TextEditingController();
  final TextEditingController _cidadeController = TextEditingController();
  final TextEditingController _estadoController = TextEditingController();
  final TextEditingController _complementoController = TextEditingController();

  String? _emailErro;
  String? _nomeErro;
  bool _emailCampoFocado = false;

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

  void _validarEmail() {
    final email = _emailController.text.trim();
    final emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");

    setState(() {
      if (email.isNotEmpty && !emailRegex.hasMatch(email)) {
        _emailErro = "Email inválido";
      } else {
        _emailErro = null;
      }
    });
  }

  Future<void> _onSalvarPressed() async {
    setState(() {
      _isLoading = true;
      _emailCampoFocado = true;
    });

    final email = _emailController.text.trim();
    final nome = _nomeController.text.trim();

    setState(() {
      _emailErro = null;
      _nomeErro = null;
    });

    // Valida nome
    if (nome.isEmpty) {
      setState(() => _nomeErro = "Por favor, insira o nome.");
    }

    // Valida email
    if (email.isEmpty) {
      setState(() => _emailErro = "Por favor, insira o email.");
    } else {
      _validarEmail();
    }

    // Se houver erro, parar
    if (_nomeErro != null || _emailErro != null) {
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
  }) {
    return TextField(
      controller: controller,
      cursorColor: AppColors.verdeEscuro1,
      decoration: inputDecoration(label, erro: erro),
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 16,
        color: AppColors.cinzaEscuro,
      ),
    );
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

                // Card com campos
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
                        alignment: Alignment.bottomRight,
                        children: [
                          CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.grey.shade200,
                            backgroundImage: const AssetImage(
                              "assets/images/avatar.png",
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.verdeEscuro1,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            padding: const EdgeInsets.all(6),
                            child: const Icon(
                              Icons.edit,
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Nome
                      buildCampo(
                        _nomeController,
                        "Nome completo",
                        erro: _nomeErro,
                      ),
                      const SizedBox(height: 18),
                      // Email
                      buildCampo(_emailController, "Email", erro: _emailErro),
                      const SizedBox(height: 18),
                      buildCampo(_telefoneController, "Telefone"),
                      const SizedBox(height: 18),
                      buildCampo(_cpfController, "CPF"),
                      const SizedBox(height: 18),
                      buildCampo(_enderecoController, "Logradouro"),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: buildCampo(_numeroController, "Número"),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: buildCampo(_cepController, "CEP")),
                        ],
                      ),
                      const SizedBox(height: 18),
                      buildCampo(_bairroController, "Bairro"),
                      const SizedBox(height: 18),
                      buildCampo(_cidadeController, "Cidade"),
                      const SizedBox(height: 18),
                      buildCampo(_estadoController, "Estado"),
                      const SizedBox(height: 18),
                      buildCampo(_complementoController, "Complemento"),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Botão Alterar senha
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

                // Botão Salvar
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
          onTap: (index) {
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
          },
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

/// Remove overscroll glow
class NoGlowScrollBehavior extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}
