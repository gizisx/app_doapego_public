import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/screens/editarperfil.dart';
import 'package:app_doapego/utils/custom_bottom_navbar.dart';

class MeuPerfil extends StatefulWidget {
  const MeuPerfil({Key? key}) : super(key: key);

  @override
  State<MeuPerfil> createState() => _MeuPerfilState();
}

class _MeuPerfilState extends State<MeuPerfil> {
  int _selectedIndex = 2;

  // dados locais
  String _nomeUsuario = 'João Silva';
  String _emailUsuario = 'joao.silva@email.com';
  String _telefoneUsuario = '(11) 99999-9999';
  String _cpfUsuario = '557.562.789-55';
  String _logradouroUsuario =
      'Rua falsa, n°22, Bloco B apto 13, Jardim Belval, Barueri/SP-06423-960';
  String _fotoUsuario = 'assets/fotos/brinquedo.jpg';

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      if (index == 1) {
        Navigator.pushNamed(context, '/minhasdoacoes');
      } else if (index == 0) {
        Navigator.pushNamed(context, '/home');
      }
    });
  }

  Future<void> _editarPerfil() async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => EditarPerfilPage(
              nome: _nomeUsuario,
              email: _emailUsuario,
              telefone: _telefoneUsuario,
              cpf: _cpfUsuario,
              endereco: _logradouroUsuario,
            ),
      ),
    );

    if (resultado != null && resultado is Map<String, String>) {
      setState(() {
        _nomeUsuario = resultado['nome'] ?? _nomeUsuario;
        _emailUsuario = resultado['email'] ?? _emailUsuario;
        _telefoneUsuario = resultado['telefone'] ?? _telefoneUsuario;
        _cpfUsuario = resultado['cpf'] ?? _cpfUsuario;
        _logradouroUsuario = resultado['endereco'] ?? _logradouroUsuario;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final buttonWidth = screenWidth * 0.8;
    final isSmallScreen = screenWidth < 360;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // Header
          SafeArea(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: isSmallScreen ? 16 : 24,
              ),
              child: Stack(
                children: [
                  Center(
                    child: Text(
                      'Meu Perfil',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: isSmallScreen ? 24 : 32,
                        fontWeight: FontWeight.w700,
                        color: AppColors.verdeEscuro1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Content
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 32),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color.fromARGB(125, 224, 224, 224),
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 80,
                            backgroundImage: AssetImage(_fotoUsuario),
                          ),
                          const SizedBox(height: 24),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Nome:',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Poppins',
                                color: AppColors.cinzaEscuro,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _nomeUsuario,
                              style: const TextStyle(
                                fontSize: 16,
                                fontFamily: 'Poppins',
                                color: AppColors.cinzaEscuro3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Email:',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Poppins',
                                color: AppColors.cinzaEscuro,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _emailUsuario,
                              style: const TextStyle(
                                fontSize: 16,
                                fontFamily: 'Poppins',
                                color: AppColors.cinzaEscuro3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Telefone:',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Poppins',
                                color: AppColors.cinzaEscuro,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _telefoneUsuario,
                              style: const TextStyle(
                                fontSize: 16,
                                fontFamily: 'Poppins',
                                color: AppColors.cinzaEscuro3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'CPF:',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Poppins',
                                color: AppColors.cinzaEscuro,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _cpfUsuario,
                              style: const TextStyle(
                                fontSize: 16,
                                fontFamily: 'Poppins',
                                color: AppColors.cinzaEscuro3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Endereço:',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Poppins',
                                color: AppColors.cinzaEscuro,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _logradouroUsuario,
                              style: const TextStyle(
                                fontSize: 16,
                                fontFamily: 'Poppins',
                                color: AppColors.cinzaEscuro3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          Container(
                            width: buttonWidth,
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
                                  color: AppColors.cinzaEscuro2.withOpacity(
                                    0.25,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: _editarPerfil,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.cinzaEscuro2,
                                elevation: 0,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 24,
                                  horizontal: 24,
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.edit,
                                    color: AppColors.vermelhoEscuro1,
                                    size: 24,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Editar dados',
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
                          const SizedBox(height: 16),
                          Container(
                            width: buttonWidth,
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
                                  color: AppColors.cinzaEscuro2.withOpacity(
                                    0.25,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.pushNamed(context, '/configuracoes');
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.cinzaEscuro2,
                                elevation: 0,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 24,
                                  horizontal: 24,
                                ),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.settings,
                                    color: AppColors.vermelhoEscuro1,
                                    size: 24,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Configurações',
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
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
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
