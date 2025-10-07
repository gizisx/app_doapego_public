import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/screens/detalhesong.dart';
import 'package:app_doapego/utils/custom_bottom_navbar.dart';
import '../config.dart';
import 'doar.dart';

class OngComEndereco {
  final int id;
  final String nome;
  final String fotoPerfil;
  final String estado;
  final String cidade;
  final String statusOng;

  OngComEndereco({
    required this.id,
    required this.nome,
    required this.fotoPerfil,
    required this.estado,
    required this.cidade,
    required this.statusOng,
  });

  String get localFormatado => '$cidade - $estado';

  factory OngComEndereco.fromJson(Map<String, dynamic> json) {
    final ongJson = json['ong'];
    return OngComEndereco(
      id: ongJson['id'],
      nome: ongJson['nome'],
      fotoPerfil: ongJson['fotoPerfil'],
      estado: json['estado'] ?? '', // do endereço
      cidade: json['cidade'] ?? '', // do
      statusOng: ongJson['statusOng'] ?? '',
    );
  }
}

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late Future<List<OngComEndereco>> _ongsFuture;
  int _selectedIndex = 0;
  bool _isSearchHovered = false;

  // Variáveis para pesquisa
  List<OngComEndereco> _todasOngs = [];
  List<OngComEndereco> _ongsFiltradas = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ongsFuture = carregarOngs();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      if (index == 2) {
        Navigator.pushNamed(context, '/meuperfil');
      } else if (index == 1) {
        Navigator.pushNamed(context, '/minhasdoacoes');
      }
    });
  }

  Future<List<OngComEndereco>> carregarOngs() async {
    final urlOngs = (Uri.parse('$baseUrl/ongs'));
    final urlEnderecos = (Uri.parse('$baseUrl/enderecos-ong'));

    try {
      final responseOngs = await http.get(urlOngs);
      final responseEnderecos = await http.get(urlEnderecos);

      if (responseOngs.statusCode == 200 &&
          responseEnderecos.statusCode == 200) {
        final dynamic decodedOngs = json.decode(
          utf8.decode(responseOngs.bodyBytes),
        );
        final dynamic decodedEnderecos = json.decode(
          utf8.decode(responseEnderecos.bodyBytes),
        );

        final List<dynamic> dataOngs = decodedOngs['items'] ?? [];
        final List<dynamic> dataEnderecos = decodedEnderecos['items'] ?? [];

        final Map<int, dynamic> enderecoPorOng = {};
        for (var endereco in dataEnderecos) {
          if (endereco != null &&
              endereco['ong'] != null &&
              endereco['ong']['id'] != null) {
            enderecoPorOng[endereco['ong']['id']] = endereco;
          }
        }

        // Criar lista final
        final ongs =
            dataOngs
                .map((ongJson) {
                  final endereco = enderecoPorOng[ongJson['id']];
                  return OngComEndereco(
                    id: ongJson['id'] ?? 0,
                    nome: ongJson['nome'] ?? '',
                    fotoPerfil: ongJson['fotoPerfil'] ?? '',
                    estado: endereco != null ? endereco['estado'] ?? '' : '',
                    cidade: endereco != null ? endereco['cidade'] ?? '' : '',
                    statusOng: ongJson['statusOng'] ?? '',
                  );
                })
                .where((ong) => ong.statusOng == "ATIVO")
                .toList();

        _todasOngs = ongs;
        _ongsFiltradas = ongs;

        return ongs;
      } else {
        throw Exception('Erro ao carregar dados do servidor');
      }
    } catch (e) {
      _todasOngs = [];
      _ongsFiltradas = [];
      throw Exception(
        'Não foi possível carregar as ONGs. Verifique sua conexão.',
      );
    }
  }

  void _filtrarOngs(String query) {
    setState(() {
      if (query.isEmpty) {
        _ongsFiltradas = _todasOngs;
      } else {
        _ongsFiltradas =
            _todasOngs
                .where(
                  (ong) =>
                      ong.nome.toLowerCase().contains(query.toLowerCase()) ||
                      ong.localFormatado.toLowerCase().contains(
                        query.toLowerCase(),
                      ),
                )
                .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final isMediumScreen = screenWidth < 600;
    final isDesktop = screenWidth > 800;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Cabeçalho principal
            SliverAppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Colors.white,
              elevation: 0,
              pinned: false,
              floating: false,
              expandedHeight: isSmallScreen ? 160 : 200,
              flexibleSpace: FlexibleSpaceBar(
                background: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? (screenWidth - 600) / 2 + 24 : 24.0,
                    vertical: 16,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Center(
                        child: Text(
                          'DOAPEGO',
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            fontSize: isSmallScreen ? 20 : 24,
                            fontWeight: FontWeight.w900,
                            color: AppColors.amareloClaro,
                          ),
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 24 : 32),
                      Center(
                        child: Text(
                          'Boas-vindas!',
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: isSmallScreen ? 24 : 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.verdeEscuro1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Text(
                          'Doe brinquedos e transforme infâncias!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: isSmallScreen ? 14 : 16,
                            color: AppColors.cinzaClaro,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Barra de pesquisa
            SliverAppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Colors.white,
              elevation: 0,
              pinned: true,
              toolbarHeight: isSmallScreen ? 64 : 72,
              flexibleSpace: Padding(
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? (screenWidth - 600) / 2 + 24 : 24,
                  16,
                  isDesktop ? (screenWidth - 600) / 2 + 24 : 24,
                  8,
                ),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    constraints:
                        isDesktop ? const BoxConstraints(maxWidth: 600) : null,
                    child: MouseRegion(
                      onEnter: (_) => setState(() => _isSearchHovered = true),
                      onExit: (_) => setState(() => _isSearchHovered = false),
                      child: TextField(
                        cursorColor: AppColors.cinzaEscuro,
                        controller: _searchController,
                        onChanged: _filtrarOngs,
                        decoration: InputDecoration(
                          hintText: 'Pesquisar ONGs...',
                          hintStyle: TextStyle(
                            color: AppColors.cinzaClaro,
                            fontFamily: 'Poppins',
                            fontSize: isSmallScreen ? 14 : 16,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: AppColors.cinzaClaro,
                            size: isSmallScreen ? 20 : 24,
                          ),
                          suffixIcon:
                              (_searchController.text ?? '').isNotEmpty
                                  ? IconButton(
                                    icon: Icon(
                                      Icons.clear,
                                      color: AppColors.cinzaClaro,
                                      size: isSmallScreen ? 20 : 24,
                                    ),
                                    onPressed: () {
                                      _searchController.clear();
                                      _filtrarOngs('');
                                    },
                                  )
                                  : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.cinzaClaro,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.cinzaClaro,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.cinzaClaro,
                              width: 2,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        style: const TextStyle(
                          fontSize: 16,
                          fontFamily: 'Poppins',
                          color: AppColors.cinzaEscuro2,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Lista de ONGs
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? (screenWidth - 600) / 2 + 24 : 24,
                vertical: 16,
              ),
              sliver: SliverToBoxAdapter(
                child: Container(
                  constraints:
                      isDesktop ? const BoxConstraints(maxWidth: 600) : null,
                  child: FutureBuilder<List<OngComEndereco>>(
                    future: _ongsFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.cinzaClaro,
                          ),
                        );
                      } else if (snapshot.hasError) {
                        return const Center(
                          child: Text('Erro ao carregar ONGs'),
                        );
                      } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(
                          child: Text('Nenhuma ONG encontrada'),
                        );
                      } else {
                        // Usar lista filtrada se houver pesquisa, senão usar dados do snapshot
                        final ongs =
                            _searchController.text.isNotEmpty
                                ? _ongsFiltradas
                                : snapshot.data!;

                        if (ongs.isEmpty && _searchController.text.isNotEmpty) {
                          return Container(
                            height: 300,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 64,
                                    color: AppColors.cinzaClaro,
                                  ),
                                  SizedBox(height: 16),
                                  Text(
                                    'Nenhuma ONG encontrada',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: isSmallScreen ? 16 : 18,
                                      fontFamily: 'Poppins',
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.cinzaEscuro,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Tente pesquisar com outros termos',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: isSmallScreen ? 14 : 16,
                                      fontFamily: 'Poppins',
                                      color: AppColors.cinzaClaro,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return Column(
                          children:
                              ongs.map((ong) {
                                return Container(
                                  margin: EdgeInsets.only(
                                    bottom: isSmallScreen ? 16 : 24,
                                  ),
                                  padding: EdgeInsets.all(
                                    isSmallScreen ? 12 : 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.grey.shade300,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child:
                                            ong.fotoPerfil.isNotEmpty
                                                ? Image.network(
                                                  ong.fotoPerfil,
                                                  width:
                                                      isSmallScreen ? 60 : 80,
                                                  height:
                                                      isSmallScreen ? 60 : 80,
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
                                                    return Container(
                                                      width:
                                                          isSmallScreen
                                                              ? 60
                                                              : 80,
                                                      height:
                                                          isSmallScreen
                                                              ? 60
                                                              : 80,
                                                      color:
                                                          Colors.grey.shade300,
                                                      child: Icon(
                                                        Icons.image,
                                                        color:
                                                            Colors
                                                                .grey
                                                                .shade600,
                                                      ),
                                                    );
                                                  },
                                                )
                                                : Container(
                                                  width:
                                                      isSmallScreen ? 60 : 80,
                                                  height:
                                                      isSmallScreen ? 60 : 80,
                                                  color: Colors.grey.shade300,
                                                  child: Icon(
                                                    Icons.image,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                ),
                                      ),
                                      SizedBox(width: isSmallScreen ? 12 : 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 4,
                                                  ),
                                              child: Text(
                                                ong.nome,
                                                style: TextStyle(
                                                  fontFamily: 'Poppins',
                                                  fontWeight: FontWeight.bold,
                                                  fontSize:
                                                      isSmallScreen ? 14 : 16,
                                                  color: AppColors.cinzaEscuro,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.location_on,
                                                  size: isSmallScreen ? 14 : 16,
                                                  color: AppColors.verdeEscuro1,
                                                ),
                                                const SizedBox(width: 4),
                                                Expanded(
                                                  child: Text(
                                                    ong.localFormatado,
                                                    style: TextStyle(
                                                      fontFamily: 'Poppins',
                                                      fontSize:
                                                          isSmallScreen
                                                              ? 10
                                                              : 12,
                                                      color:
                                                          AppColors.cinzaClaro,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(
                                              height: isSmallScreen ? 12 : 16,
                                            ),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.end,
                                              children: [
                                                Flexible(
                                                  child: SizedBox(
                                                    width:
                                                        isSmallScreen ? 80 : 96,
                                                    child: ElevatedButton(
                                                      onPressed:
                                                          () => Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder:
                                                                  (
                                                                    context,
                                                                  ) => Doar(
                                                                    ongId:
                                                                        ong.id
                                                                            .toString(),
                                                                  ),
                                                            ),
                                                          ),

                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            AppColors
                                                                .vermelhoEscuro1,
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                24,
                                                              ),
                                                        ),
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              vertical:
                                                                  isSmallScreen
                                                                      ? 12
                                                                      : 16,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        'DOAR',
                                                        style: TextStyle(
                                                          fontFamily: 'Poppins',
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize:
                                                              isSmallScreen
                                                                  ? 10
                                                                  : 12,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Flexible(
                                                  child: SizedBox(
                                                    width:
                                                        isSmallScreen
                                                            ? 88
                                                            : 104,
                                                    child: ElevatedButton(
                                                      onPressed:
                                                          () => Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder:
                                                                  (
                                                                    context,
                                                                  ) => DetalhesOng(
                                                                    ongId:
                                                                        ong.id,
                                                                    nomeOng:
                                                                        ong.nome,
                                                                    localOng:
                                                                        ong.localFormatado,
                                                                    imagemOng:
                                                                        ong.fotoPerfil,
                                                                  ),
                                                            ),
                                                          ),
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            Colors.white,
                                                        foregroundColor:
                                                            AppColors
                                                                .vermelhoEscuro1,
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                24,
                                                              ),
                                                          side: const BorderSide(
                                                            color:
                                                                AppColors
                                                                    .vermelhoEscuro1,
                                                          ),
                                                        ),
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              vertical:
                                                                  isSmallScreen
                                                                      ? 12
                                                                      : 16,
                                                            ),
                                                      ),
                                                      child: Text(
                                                        'VER MAIS',
                                                        style: TextStyle(
                                                          fontFamily: 'Poppins',
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize:
                                                              isSmallScreen
                                                                  ? 10
                                                                  : 12,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                        );
                      }
                    },
                  ),
                ),
              ),
            ),
            SliverPadding(padding: const EdgeInsets.only(bottom: 24)),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}
