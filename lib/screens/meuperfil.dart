import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:typed_data';
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/screens/editarperfil.dart';
import 'package:app_doapego/utils/custom_bottom_navbar.dart';
import 'package:app_doapego/services/authservice.dart';
import '../config.dart';
import 'package:app_doapego/utils/colors.dart';

class Usuario {
  final int id;
  final String nome;
  final String email;
  final String senha;
  final String telefone;
  final String fotoPerfil;
  final String cpf;
  final String cep;
  final String estado;
  final String cidade;
  final String bairro;
  final String numero;
  final String logradouro;
  final String complemento;
  final String latitude;
  final String longitude;

  Usuario({
    required this.id,
    required this.nome,
    required this.email,
    required this.senha,
    required this.telefone,
    required this.fotoPerfil,
    required this.cpf,
    required this.cep,
    required this.estado,
    required this.cidade,
    required this.bairro,
    required this.numero,
    required this.logradouro,
    required this.complemento,
    required this.latitude,
    required this.longitude,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] ?? 0,
      nome: json['nome'] ?? '',
      email: json['email'] ?? '',
      telefone: json['telefone'] ?? '',
      fotoPerfil: json['fotoPerfil'] ?? '',
      cpf: json['cpf'] ?? '',
      cep: json['cep'] ?? '',
      estado: json['estado'] ?? '',
      cidade: json['cidade'] ?? '',
      bairro: json['bairro'] ?? '',
      numero: json['numero'] ?? '',
      logradouro: json['logradouro'] ?? '',
      complemento: json['complemento'] ?? '',
      latitude: json['latitude'] ?? '',
      longitude: json['longitude'] ?? '',
      senha: json['senha'] ?? '',
    );
  }

  String get enderecoCompleto {
    String cepFormatado =
        cep.length == 8 ? '${cep.substring(0, 5)}-${cep.substring(5)}' : cep;
    String complementoTexto = complemento.isNotEmpty ? ', $complemento' : '';
    return "$logradouro, $numero$complementoTexto\n$bairro - $cidade/$estado\nCEP: $cepFormatado";
  }
}

class MeuPerfil extends StatefulWidget {
  const MeuPerfil({Key? key}) : super(key: key);

  @override
  State<MeuPerfil> createState() => _MeuPerfilState();
}

class _MeuPerfilState extends State<MeuPerfil> {
  int _selectedIndex = 2;
  Usuario? _usuario;
  bool _isLoading = true;

  String formatarCpf(String cpf) {
    if (cpf.length != 11) return cpf;
    return '${cpf.substring(0, 3)}.${cpf.substring(3, 6)}.${cpf.substring(6, 9)}-${cpf.substring(9)}';
  }

  String formatarTelefone(String telefone) {
    String digits = telefone.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 11) {
      return '(${digits.substring(0, 2)}) ${digits.substring(2, 7)}-${digits.substring(7)}';
    } else if (digits.length == 10) {
      return '(${digits.substring(0, 2)}) ${digits.substring(2, 6)}-${digits.substring(6)}';
    }
    return telefone;
  }

  String formatarCep(String cep) {
    if (cep.length == 8) {
      return '${cep.substring(0, 5)}-${cep.substring(5)}';
    }
    return cep;
  }

  @override
  void initState() {
    super.initState();
    _carregarDadosUsuario();
  }

  Future<void> _carregarDadosUsuario() async {
    try {
      final isLoggedIn = await AuthService.isLoggedIn();

      if (!isLoggedIn) {
        print('DEBUG: Usuário não está logado, redirecionando para login');
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
        return;
      }

      final userId = await AuthService.getUserId();
      final token = await AuthService.getToken();

      print('DEBUG: userId = $userId');
      print('DEBUG: token = $token');

      final url = '$baseUrl/usuarios/$userId';
      print('DEBUG: URL = $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print('DEBUG: Status Code = ${response.statusCode}');
      print('DEBUG: Response Body = ${response.body}');

      if (response.statusCode == 200) {
        final decodedBody = utf8.decode(response.bodyBytes);
        final data = json.decode(decodedBody);
        print('DEBUG: Dados decodificados = $data');
        print('DEBUG: Campo senha no JSON: ${data['senha']}');
        print('DEBUG: Senha existe no JSON? ${data.containsKey('senha')}');
        setState(() {
          _usuario = Usuario.fromJson(data);
          _isLoading = false;
        });
        print('DEBUG: Usuario carregado: ${_usuario?.nome}');
      } else {
        print('DEBUG: Erro na requisição: ${response.statusCode}');
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print('DEBUG: Exceção capturada: $e');
      setState(() => _isLoading = false);
    }
  }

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
    if (_usuario == null) return;

    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => EditarPerfilPage(
              id: _usuario!.id,
              nome: _usuario!.nome,
              email: _usuario!.email,
              senha: _usuario!.senha,
              telefone: _usuario!.telefone,
              fotoPerfil: _usuario!.fotoPerfil,
              cpf: _usuario!.cpf,
              ativo: true,
              cep: _usuario!.cep,
              estado: _usuario!.estado,
              cidade: _usuario!.cidade,
              bairro: _usuario!.bairro,
              numero: _usuario!.numero,
              logradouro: _usuario!.logradouro,
              complemento: _usuario!.complemento,
              latitude: _usuario!.latitude,
              longitude: _usuario!.longitude,
            ),
      ),
    );

    if (resultado == true) {
      _carregarDadosUsuario(); // recarrega
    }

    if (resultado != null && resultado is Map<String, String>) {
      setState(() {
        _usuario = Usuario(
          id: _usuario!.id,
          nome: resultado['nome'] ?? _usuario!.nome,
          email: resultado['email'] ?? _usuario!.email,
          telefone: resultado['telefone'] ?? _usuario!.telefone,
          cpf: resultado['cpf'] ?? _usuario!.cpf,
          fotoPerfil: _usuario!.fotoPerfil,
          cep: _usuario!.cep,
          estado: _usuario!.estado,
          cidade: _usuario!.cidade,
          bairro: _usuario!.bairro,
          numero: _usuario!.numero,
          logradouro: _usuario!.logradouro,
          complemento: _usuario!.complemento,
          longitude: _usuario!.longitude,
          latitude: _usuario!.latitude,
          senha: _usuario!.senha,
        );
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
          Expanded(
            child:
                _isLoading
                    ? const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.cinzaClaro,
                        ),
                      ),
                    )
                    : SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Column(
                          children: [
                            const SizedBox(height: 16),
                            Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 32,
                              ),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: const Color.fromARGB(
                                    125,
                                    224,
                                    224,
                                    224,
                                  ),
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
                                    backgroundColor: Colors.grey.shade300,
                                    child: ClipOval(
                                      child:
                                          _usuario != null &&
                                                  _usuario!
                                                      .fotoPerfil
                                                      .isNotEmpty
                                              ? Image.network(
                                                _usuario!.fotoPerfil,
                                                width: 160,
                                                height: 160,
                                                fit: BoxFit.cover,
                                                headers: {
                                                  'User-Agent':
                                                      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
                                                },
                                                errorBuilder: (
                                                  context,
                                                  error,
                                                  stackTrace,
                                                ) {
                                                  return Icon(
                                                    Icons.person,
                                                    size: 80,
                                                    color: Colors.grey.shade600,
                                                  );
                                                },
                                              )
                                              : Icon(
                                                Icons.person,
                                                size: 80,
                                                color: Colors.grey.shade600,
                                              ),
                                    ),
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
                                      _usuario?.nome.isNotEmpty == true
                                          ? _usuario!.nome
                                          : 'Não informado',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontFamily: 'Poppins',
                                        color:
                                            _usuario?.nome.isNotEmpty == true
                                                ? AppColors.cinzaEscuro3
                                                : Colors.grey,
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
                                      _usuario?.email.isNotEmpty == true
                                          ? _usuario!.email
                                          : 'Não informado',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontFamily: 'Poppins',
                                        color:
                                            _usuario?.email.isNotEmpty == true
                                                ? AppColors.cinzaEscuro3
                                                : Colors.grey,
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
                                      _usuario?.cpf.isNotEmpty == true
                                          ? formatarCpf(_usuario!.cpf)
                                          : 'Não informado',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontFamily: 'Poppins',
                                        color:
                                            _usuario?.cpf.isNotEmpty == true
                                                ? AppColors.cinzaEscuro3
                                                : Colors.grey,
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
                                      _usuario?.telefone.isNotEmpty == true
                                          ? formatarTelefone(_usuario!.telefone)
                                          : 'Não informado',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontFamily: 'Poppins',
                                        color:
                                            _usuario?.telefone.isNotEmpty ==
                                                    true
                                                ? AppColors.cinzaEscuro3
                                                : Colors.grey,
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
                                      _usuario != null &&
                                              _usuario!.logradouro.isNotEmpty
                                          ? _usuario!.enderecoCompleto
                                          : 'Não informado',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontFamily: 'Poppins',
                                        color:
                                            _usuario != null &&
                                                    _usuario!
                                                        .logradouro
                                                        .isNotEmpty
                                                ? AppColors.cinzaEscuro3
                                                : Colors.grey,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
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
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 24,
                                          horizontal: 24,
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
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
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.pushNamed(
                                          context,
                                          '/configuracoes',
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: AppColors.cinzaEscuro2,
                                        elevation: 0,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 24,
                                          horizontal: 24,
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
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
