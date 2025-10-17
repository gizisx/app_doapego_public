import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/utils/custom_bottom_navbar.dart';
import 'package:app_doapego/services/ongservice.dart';
import 'package:app_doapego/utils/unformat.dart';
import 'doar.dart';

class DetalhesOng extends StatefulWidget {
  final int? ongId;
  final String? nomeOng;
  final String? localOng;
  final String? imagemOng;

  const DetalhesOng({
    super.key,
    this.ongId,
    this.nomeOng,
    this.localOng,
    this.imagemOng,
  });

  @override
  State<DetalhesOng> createState() => _DetalhesOngState();
}

class _DetalhesOngState extends State<DetalhesOng> {
  int _selectedIndex = 0;
  Map<String, dynamic>? _ongData;
  Map<String, dynamic>? _enderecoData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOngData();
  }

  Future<void> _loadOngData() async {
    if (widget.ongId == null) {
      setState(() {
        _error = 'ID da ONG não fornecido';
        _isLoading = false;
      });
      return;
    }

    try {
      final ongData = await OngService.getOngById(widget.ongId!);
      final enderecoData = await OngService.getEnderecoOng(widget.ongId!);

      setState(() {
        _ongData = ongData;
        _enderecoData = enderecoData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Erro ao carregar dados da ONG';
        _isLoading = false;
      });
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      if (index == 1) {
        Navigator.pushNamed(context, '/minhasdoacoes');
      } else if (index == 0) {
        Navigator.pushNamed(context, '/home');
      } else if (index == 2) {
        Navigator.pushNamed(context, '/meuperfil');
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
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            shadowColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            toolbarHeight: isSmallScreen ? 80 : 104,
            automaticallyImplyLeading: false,
            pinned: false,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back_ios_new,
                color: AppColors.cinzaEscuro3,
                size: isSmallScreen ? 20 : 24,
              ),
              onPressed: () {
                Navigator.pop(context);
              },
            ),
            title: Text(
              'Detalhes da ONG',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: isSmallScreen ? 24 : 32,
                fontWeight: FontWeight.w700,
                color: AppColors.verdeEscuro1,
              ),
            ),
            centerTitle: true,
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal:
                  isDesktop
                      ? (screenWidth - 600) / 2
                      : isSmallScreen
                      ? 4.0
                      : 8.0,
            ),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                SizedBox(height: isSmallScreen ? 12 : 16),
                Container(
                  constraints:
                      isDesktop ? const BoxConstraints(maxWidth: 600) : null,
                  margin: EdgeInsets.symmetric(
                    horizontal:
                        isDesktop
                            ? 0
                            : isSmallScreen
                            ? 16
                            : isMediumScreen
                            ? 24
                            : 32,
                  ),
                  padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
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
                      // Foto da ONG
                      if (!_isLoading && _ongData != null)
                        Container(
                          height:
                              isSmallScreen
                                  ? 150
                                  : isMediumScreen
                                  ? 180
                                  : 200,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child:
                                _ongData!['fotoPerfil'] != null &&
                                        _ongData!['fotoPerfil']
                                            .toString()
                                            .isNotEmpty
                                    ? Image.network(
                                      _ongData!['fotoPerfil'],
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      loadingBuilder: (
                                        context,
                                        child,
                                        loadingProgress,
                                      ) {
                                        if (loadingProgress == null)
                                          return child;
                                        return Container(
                                          color: Colors.grey.shade200,
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    AppColors.cinzaClaro,
                                                  ),
                                              value:
                                                  loadingProgress
                                                              .expectedTotalBytes !=
                                                          null
                                                      ? loadingProgress
                                                              .cumulativeBytesLoaded /
                                                          loadingProgress
                                                              .expectedTotalBytes!
                                                      : null,
                                            ),
                                          ),
                                        );
                                      },
                                      errorBuilder: (
                                        context,
                                        error,
                                        stackTrace,
                                      ) {
                                        return Container(
                                          color: Colors.grey.shade300,
                                          child: Center(
                                            child: Icon(
                                              Icons.broken_image,
                                              color: Colors.grey.shade200,
                                              size: 48,
                                            ),
                                          ),
                                        );
                                      },
                                    )
                                    : Container(
                                      color: Colors.grey.shade300,
                                      child: Center(
                                        child: Icon(
                                          Icons.image,
                                          color: Colors.grey.shade600,
                                          size: 48,
                                        ),
                                      ),
                                    ),
                          ),
                        ),
                      SizedBox(height: isSmallScreen ? 16 : 24),
                      if (_isLoading)
                        const Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.cinzaClaro,
                            ),
                          ),
                        )
                      else if (_error != null)
                        Center(
                          child: Text(
                            _error!,
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: isSmallScreen ? 14 : 16,
                            ),
                          ),
                        )
                      else if (_ongData != null)
                        ..._buildOngDetails(isSmallScreen),
                    ],
                  ),
                ),
                SizedBox(height: isSmallScreen ? 16 : 24),
                if (!_isLoading && _error == null)
                  Center(
                    child: SizedBox(
                      width:
                          isSmallScreen
                              ? screenWidth * 0.50
                              : screenWidth * 0.40,
                      height: isSmallScreen ? 48 : 52,
                      child: ElevatedButton(
                        onPressed:
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) =>
                                        Doar(ongId: widget.ongId.toString()),
                              ),
                            ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.vermelhoEscuro1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(40),
                          ),
                          padding: EdgeInsets.zero,
                          elevation: 2,
                        ),
                        child: Center(
                          child: Text(
                            'DOAR',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                              fontSize: isSmallScreen ? 20 : 24,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                SizedBox(height: isSmallScreen ? 24 : 40),
              ]),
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

  List<Widget> _buildOngDetails(bool isSmallScreen) {
    return [
      Text(
        _ongData!['nome'] ?? 'Nome não disponível',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: isSmallScreen ? 16 : 18,
          fontWeight: FontWeight.bold,
          fontFamily: 'Poppins',
          color: AppColors.cinzaEscuro,
        ),
      ),
      SizedBox(height: isSmallScreen ? 16 : 24),
      if (_ongData!['descricao'] != null &&
          _ongData!['descricao'].toString().trim().isNotEmpty)
        ..._buildDescription(_ongData!['descricao'], isSmallScreen),
      ..._buildField('Email:', _getValue(_ongData!['email']), isSmallScreen),
      ..._buildField(
        'Telefone:',
        _getPhoneValue(_ongData!['telefone']),
        isSmallScreen,
      ),
      ..._buildField(
        'WhatsApp:',
        _getPhoneValue(_ongData!['whatsapp']),
        isSmallScreen,
      ),
      ..._buildField(
        'Fundação:',
        _getDateValue(_ongData!['fundacao']),
        isSmallScreen,
      ),
      ..._buildEndereco(isSmallScreen),
      ..._buildField(
        'Status:',
        _getValue(_ongData!['statusOng']),
        isSmallScreen,
      ),
    ];
  }

  String _getValue(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'Não informado';
    }
    String stringValue = value.toString().toLowerCase();
    return stringValue[0].toUpperCase() + stringValue.substring(1);
  }

  String _getPhoneValue(dynamic value) {
    if (value == null || value.toString().trim().isEmpty) {
      return 'Não informado';
    }
    return formatPhoneDisplay(value.toString());
  }

  String _getDateValue(dynamic value) {
    if (value == null) {
      return 'Não informado';
    }
    return _formatDate(value.toString());
  }

  List<Widget> _buildField(String label, String value, bool isSmallScreen) {
    return [
      SizedBox(height: isSmallScreen ? 12 : 16),
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : 16,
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
          value,
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : 16,
            fontFamily: 'Poppins',
            color: AppColors.cinzaEscuro3,
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildDescription(String description, bool isSmallScreen) {
    return [
      SizedBox(height: isSmallScreen ? 12 : 16),
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          description,
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : 16,
            fontFamily: 'Poppins',
            color: AppColors.cinzaEscuro3,
            height: 1.5,
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildEndereco(bool isSmallScreen) {
    String endereco = 'Não informado';

    if (_enderecoData != null) {
      String enderecoTemp = '';

      if (_enderecoData!['logradouro'] != null &&
          _enderecoData!['logradouro'].toString().isNotEmpty) {
        enderecoTemp += _enderecoData!['logradouro'];
        if (_enderecoData!['numero'] != null &&
            _enderecoData!['numero'].toString().isNotEmpty) {
          enderecoTemp += ', ${_enderecoData!['numero']}';
        }
      }

      if (_enderecoData!['bairro'] != null &&
          _enderecoData!['bairro'].toString().isNotEmpty) {
        if (enderecoTemp.isNotEmpty) enderecoTemp += '\n';
        enderecoTemp += _enderecoData!['bairro'];
      }

      if (_enderecoData!['cidade'] != null &&
          _enderecoData!['cidade'].toString().isNotEmpty) {
        if (_enderecoData!['bairro'] != null &&
            _enderecoData!['bairro'].toString().isNotEmpty) {
          enderecoTemp += ' - ';
        } else if (enderecoTemp.isNotEmpty) {
          enderecoTemp += '\n';
        }
        enderecoTemp += _enderecoData!['cidade'];

        if (_enderecoData!['estado'] != null &&
            _enderecoData!['estado'].toString().isNotEmpty) {
          enderecoTemp += '/${_enderecoData!['estado']}';
        }
      }

      if (enderecoTemp.isNotEmpty) {
        endereco = enderecoTemp;
      }
    }

    return [
      SizedBox(height: isSmallScreen ? 12 : 16),
      Align(
        alignment: Alignment.centerLeft,
        child: Text(
          'Endereço:',
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : 16,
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
          endereco,
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : 16,
            fontFamily: 'Poppins',
            color: AppColors.cinzaEscuro3,
          ),
        ),
      ),
    ];
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}
