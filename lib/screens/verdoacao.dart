import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/widgets/custom_popup.dart';
import 'package:app_doapego/services/donationservice.dart';
import '../config.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:app_doapego/services/authservice.dart';
import 'detalhesong.dart';

class DonationData {
  final int id;
  final String nome;
  final String dataDoacao;
  final String status;
  final String categoriaDoacao;
  final int ongId;
  final String ongNome;
  final String usuarioNome;
  final String usuarioEmail;
  final List<String> imageUrls;

  DonationData({
    required this.id,
    required this.nome,
    required this.dataDoacao,
    required this.status,
    required this.categoriaDoacao,
    required this.ongId,
    required this.ongNome,
    required this.usuarioNome,
    required this.usuarioEmail,
    required this.imageUrls,
  });

  factory DonationData.fromJson(Map<String, dynamic> json) {
    return DonationData(
      id: json['id'],
      nome: json['nome'],
      dataDoacao: json['dataDoacao'],
      status: json['status'],
      categoriaDoacao: json['categoriaDoacao'],
      ongId: json['ongId'],
      ongNome: json['ongNome'],
      usuarioNome: json['usuarioNome'],
      usuarioEmail: json['usuarioEmail'],
      imageUrls:
          (json['arquivosDoacao'] as List)
              .map((file) => file['link'] as String)
              .toList(),
    );
  }
}

class VerDoacao extends StatefulWidget {
  final int donationId; // obrigatório
  const VerDoacao({super.key, required this.donationId});

  @override
  State<VerDoacao> createState() => _VerDoacaoPageState();
}

class _VerDoacaoPageState extends State<VerDoacao> {
  int _selectedIndex = 1;
  late Future<DonationData> _donationData;

  @override
  void initState() {
    super.initState();
    _donationData = _loadDonation();
  }

  Future<DonationData> _loadDonation() async {
    final json = await DonationService.getDonationById(widget.donationId);
    return DonationData.fromJson(json);
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _selectedIndex = index;
    });
    if (index == 0) {
      Navigator.pushNamed(context, '/home');
    } else if (index == 2) {
      Navigator.pushNamed(context, '/meuperfil');
    }
  }

  String traduzirStatus(String status) {
    switch (status) {
      case 'ANALISE':
        return 'Em análise';
      case 'COLETADA':
        return 'Coletada';
      case 'RECUSADA':
        return 'Recusada';
      case 'PENDENTE':
        return 'Pendente';
      case 'CANCELADA':
        return 'Cancelada';
      case 'APROVADA':
        return 'Aprovada'; // 🔽 CORRIGIDO: mudou de 'Aprovada' para 'Aprovada'
      default:
        return status; // caso venha algo inesperado
    }
  }

  // 🔽 NOVO MÉTODO: Verificar se a doação pode ser editada
  bool _podeEditarDoacao(String status) {
    return status == 'ANALISE';
  }

  // 🔽 NOVO MÉTODO: Mostrar popup quando não pode editar
  void _mostrarPopupNaoPodeEditar(String status, {bool isCancelar = false}) {
    String mensagem = '';
    String titulo = 'Ops!';

    if (status == 'COLETADA' ||
        status == 'APROVADA' ||
        status == 'RECUSADA' ||
        status == 'PENDENTE' ||
        status == 'CANCELADA') {
      mensagem =
          isCancelar
              ? "Esta doação não pode ser cancelada no seu status atual."
              : "Esta doação não pode ser editada no seu status atual.";
    } else {
      mensagem =
          isCancelar
              ? "Esta doação não pode ser cancelada no seu status atual."
              : "Esta doação não pode ser editada no seu status atual.";
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => CustomPopup(
            title: titulo,
            message: mensagem,
            type: PopupType.error,
            onConfirm: () => Navigator.of(context).pop(),
          ),
    );
  }

  // 🔽 MÉTODO ATUALIZADO: Agora verifica se pode editar antes de navegar
  Future<void> _navegarParaEdicao(DonationData donation) async {
    if (!_podeEditarDoacao(donation.status)) {
      _mostrarPopupNaoPodeEditar(donation.status); // Para edição
      return;
    }

    int? usuarioId = await AuthService.getUserId();

    if (usuarioId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Usuário não logado!')));
      return;
    }

    Navigator.pushNamed(
      context,
      '/editarDoacao',
      arguments: {
        'doacaoId': donation.id,
        'usuarioId': usuarioId,
        'ongSelecionada': {'id': donation.ongId, 'nome': donation.ongNome},
        'enderecoOngSelecionado': null,
      },
    );
  }

  void _mostrarMaisFotos(BuildContext context, List<String> images) {
    final double dialogPadding = 16.0;
    final double spacing = 8.0;
    final double borderRadius = 12.0;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(dialogPadding),
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
                padding: EdgeInsets.all(spacing * 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 2),
                    Text(
                      'Mais fotos',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.cinzaEscuro,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    SizedBox(height: spacing + 4),

                    // Se não tiver imagens, mostra mensagem
                    if (images.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: spacing),
                        child: Text(
                          'Nenhuma foto disponível',
                          style: TextStyle(color: AppColors.cinzaClaro),
                        ),
                      )
                    else
                      GridView.count(
                        crossAxisCount: 2,
                        crossAxisSpacing: spacing,
                        mainAxisSpacing: spacing,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children:
                            images.map((link) {
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(spacing),
                                child: Image.network(
                                  link,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: 100,
                                      width: 100,
                                      color: Colors.grey[200],
                                      child: const Center(
                                        child: Icon(
                                          Icons.broken_image,
                                          color: Colors.grey,
                                          size: 48,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            }).toList(),
                      ),

                    SizedBox(height: spacing + 4),
                  ],
                ),
              ),

              // botão de fechar
              Positioned(
                top: spacing + 4,
                right: spacing + 4,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.vermelhoClaro,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _doacaoRemovida = false;

  Future<void> _cancelarDoacao(
    BuildContext context,
    String doacaoId,
    String statusAtual,
  ) async {
    // 🔽 VERIFICA SE PODE CANCELAR (apenas análises e pendentes)
    if (statusAtual != 'ANALISE') {
      _mostrarPopupNaoPodeEditar(
        statusAtual,
        isCancelar: true,
      ); // Para cancelamento
      return;
    }

    bool confirmed =
        await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder:
              (_) => CustomPopup(
                title: "Atenção!",
                message: "Você tem certeza que deseja cancelar essa doação?",
                type: PopupType.warning,
                onCancel: () => Navigator.of(context).pop(false),
                onConfirm: () => Navigator.of(context).pop(true),
              ),
        ) ??
        false;

    if (!confirmed) return;

    try {
      // PATCH para mudar status no backend
      final response = await http.patch(
        Uri.parse('$baseUrl/doacoes/$doacaoId'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"status": "CANCELADA"}),
      );

      if (response.statusCode == 200) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder:
              (_) => CustomPopup(
                title: "Sucesso!",
                message: "Doação cancelada com sucesso.",
                type: PopupType.success,
                onConfirm: () {
                  Navigator.of(context).pop(); // fecha o popup
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/minhasdoacoes',
                    (route) => false,
                  ); // vai pra tela MinhasDoacoes
                },
              ),
        );
      } else {
        throw Exception("Erro ${response.statusCode}");
      }
    } catch (error) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (_) => CustomPopup(
              title: "Erro!",
              message: "Erro ao cancelar a doação. Tente novamente.",
              type: PopupType.error,
              onConfirm: () => Navigator.of(context).pop(),
            ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;
    final verticalSpacing = screenHeight * 0.02;

    // --- AJUSTES DE RESPONSIVIDADE PARA ESPAÇAMENTO ---
    final horizontalPadding = (screenWidth * 0.04).clamp(16.0, 48.0);
    // Ajustes nos espaçamentos verticais para serem mais compactos, mas ainda responsivos
    final verticalSpacingLarge = (screenHeight * 0.04).clamp(
      24.0,
      56.0,
    ); // Levemente reduzido e com max menor
    final verticalSpacingMedium = (screenHeight * 0.015).clamp(
      12.0,
      24.0,
    ); // Mais compacto
    final verticalSpacingSmall = (screenHeight * 0.002).clamp(
      4.0,
      8.0,
    ); // Bem compacto

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: verticalSpacing * 2),

            // Header com altura suficiente para 3 linhas do título
            Container(
              height: 80, // Aumentei a altura para garantir que caibam 3 linhas
              child: Stack(
                children: [
                  // Seta à esquerda
                  Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: AppColors.cinzaEscuro3,
                        size: 24,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),

                  // Título centralizado com quebra automática de linhas
                  Align(
                    alignment: Alignment.center,
                    child: Container(
                      width:
                          MediaQuery.of(context).size.width *
                          0.75, // Limita a largura para forçar a quebra
                      child: Text(
                        'Detalhes da Doação',
                        style: TextStyle(
                          fontSize:
                              screenWidth *
                              0.08, // Mantém o tamanho original da fonte
                          fontWeight: FontWeight.bold,
                          color: AppColors.verdeEscuro1,
                          fontFamily: 'Poppins',
                          height: 1.1, // Controla o espaçamento entre linhas
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 3, // Permite até 3 linhas
                        overflow:
                            TextOverflow
                                .visible, // Garante que o texto não seja cortado
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: verticalSpacing),

            // Conteúdo principal rolável (o quadrado da doação)
            Expanded(
              child: FutureBuilder<DonationData>(
                future: _donationData,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: AppColors.cinzaClaro,
                      ),
                    );
                  } else if (snapshot.hasError) {
                    return SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(height: verticalSpacingLarge),
                          Icon(
                            Icons.error_outline,
                            color: AppColors.vermelhoEscuro1,
                            size: 48,
                          ),
                          SizedBox(height: verticalSpacingMedium),
                          Text(
                            'Ops! ${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              color: AppColors.cinzaEscuro,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(height: verticalSpacingMedium),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.laranjaClaro,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _donationData = _loadDonation();
                              });
                            },
                            child: const Text(
                              'Tentar Novamente',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          SizedBox(height: verticalSpacingLarge * 2),
                        ],
                      ),
                    );
                  } else if (snapshot.hasData) {
                    final donation = snapshot.data!;
                    DateTime data = DateTime.parse(donation.dataDoacao);
                    String dataFormatada = DateFormat(
                      'dd/MM/yyyy',
                    ).format(data);

                    // 🔽 VERIFICA SE PODE EDITAR
                    final podeEditar = _podeEditarDoacao(donation.status);

                    return SingleChildScrollView(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                      ),
                      child: Column(
                        children: [
                          SizedBox(height: verticalSpacingMedium),
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 600),
                              child: Container(
                                padding: EdgeInsets.all(
                                  horizontalPadding * 1.25,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.8),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        // 🔹 IMAGEM PRINCIPAL
                                        Align(
                                          alignment: Alignment.topCenter,
                                          child: GestureDetector(
                                            onTap: () {
                                              _mostrarMaisFotos(
                                                context,
                                                donation.imageUrls,
                                              );
                                            },
                                            child: Container(
                                              margin: const EdgeInsets.only(
                                                bottom: 16.0,
                                              ),
                                              width: screenWidth * 0.4,
                                              height: screenWidth * 0.4,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: const Color.fromARGB(
                                                      255,
                                                      79,
                                                      79,
                                                      79,
                                                    ).withOpacity(0.50),
                                                    blurRadius: 0,
                                                    offset: const Offset(6, 6),
                                                  ),
                                                ],
                                              ),
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                child: Image.network(
                                                  donation.imageUrls[0],
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (
                                                    context,
                                                    error,
                                                    stackTrace,
                                                  ) {
                                                    return Container(
                                                      color: Colors.grey[200],
                                                      child: Center(
                                                        child: Icon(
                                                          Icons.broken_image,
                                                          color:
                                                              AppColors
                                                                  .cinzaClaro,
                                                          size: 40,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),

                                        // Botões no canto superior direito do quadrado
                                        Positioned(
                                          top: 0,
                                          right: 0,
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              // 🔽 BOTÃO EDITAR - ATUALIZADO
                                              Container(
                                                width: 42,
                                                height: 42,
                                                margin: const EdgeInsets.only(
                                                  top: 4,
                                                  right: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      podeEditar
                                                          ? AppColors
                                                              .laranjaClaro
                                                          : AppColors
                                                              .cinzaClaro,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.grey
                                                          .withOpacity(0.8),
                                                      blurRadius: 8,
                                                      offset: const Offset(
                                                        0,
                                                        2,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                child: IconButton(
                                                  icon: Icon(
                                                    Icons.edit,
                                                    color: Colors.white,
                                                    size: 18,
                                                  ),
                                                  padding: EdgeInsets.zero,
                                                  constraints:
                                                      const BoxConstraints(),
                                                  onPressed:
                                                      () => _navegarParaEdicao(
                                                        donation,
                                                      ),
                                                ),
                                              ),
                                              const SizedBox(height: 10),
                                              // 🔽 BOTÃO CANCELAR - ATUALIZADO
                                              Container(
                                                width: 42,
                                                height: 42,
                                                margin: const EdgeInsets.only(
                                                  right: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.grey
                                                          .withOpacity(0.8),
                                                      blurRadius: 8,
                                                      offset: const Offset(
                                                        0,
                                                        2,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                child: IconButton(
                                                  icon: Icon(
                                                    Icons.delete,
                                                    color:
                                                        (donation.status ==
                                                                'ANALISE')
                                                            ? Colors.red
                                                            : AppColors
                                                                .cinzaClaro,
                                                    size: 18,
                                                  ),
                                                  padding: EdgeInsets.zero,
                                                  constraints:
                                                      const BoxConstraints(),
                                                  onPressed: () {
                                                    _cancelarDoacao(
                                                      context,
                                                      donation.id.toString(),
                                                      donation.status,
                                                    );
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        // Botão de "+fotos"
                                        Positioned(
                                          top: screenWidth * 0.4 - 32,
                                          left:
                                              (screenWidth -
                                                      (screenWidth * 0.6)) /
                                                  2 +
                                              12,
                                          child: GestureDetector(
                                            onTap: () {
                                              _mostrarMaisFotos(
                                                context,
                                                donation.imageUrls,
                                              );
                                            },
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.black54,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                '${donation.imageUrls.length} ${donation.imageUrls.length == 1 ? 'foto' : 'fotos'}',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontFamily: 'Poppins',
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: verticalSpacingMedium + 2),

                                    Text(
                                      '${donation.nome}',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Poppins',
                                        color: AppColors.cinzaEscuro,
                                      ),
                                    ),

                                    SizedBox(height: verticalSpacingMedium),

                                    Wrap(
                                      alignment: WrapAlignment.center,
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        categoriaChip(donation.categoriaDoacao),
                                      ],
                                    ),

                                    SizedBox(height: verticalSpacingMedium + 8),

                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.child_care,
                                          color: AppColors.verdeEscuro1,
                                          size: 24,
                                        ),
                                        SizedBox(width: horizontalPadding / 4),
                                        Expanded(
                                          child: RichText(
                                            text: TextSpan(
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontFamily: 'Poppins',
                                                color: AppColors.cinzaEscuro,
                                              ),
                                              children: [
                                                TextSpan(
                                                  text: 'ONG: ',
                                                  style: TextStyle(
                                                    color:
                                                        AppColors.verdeEscuro1,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: donation.ongNome,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: horizontalPadding / 2),

                                        // Botão pequeno com sombra
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey.withOpacity(
                                                  0.8,
                                                ),
                                                blurRadius: 8,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                          ),
                                          child: IconButton(
                                            icon: Icon(
                                              Icons.open_in_new,
                                              size: 20,
                                              color: AppColors.verdeEscuro1,
                                            ),
                                            onPressed: () {
                                              final ongId = donation.ongId;
                                              print(
                                                '🟢 ID da ONG dentro do botão: $ongId',
                                              );

                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder:
                                                      (context) => DetalhesOng(
                                                        ongId: donation.ongId,
                                                        nomeOng:
                                                            donation.ongNome,
                                                      ),
                                                ),
                                              );
                                            },
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: verticalSpacingSmall / 9),

                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.info_outline,
                                          color: AppColors.vermelhoEscuro1,
                                          size: 24,
                                        ),
                                        SizedBox(width: horizontalPadding / 4),
                                        Expanded(
                                          child: RichText(
                                            text: TextSpan(
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontFamily: 'Poppins',
                                                color: AppColors.cinzaEscuro,
                                              ),
                                              children: [
                                                TextSpan(
                                                  text: 'Status: ',
                                                  style: TextStyle(
                                                    color:
                                                        AppColors
                                                            .vermelhoEscuro1,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: traduzirStatus(
                                                    donation.status,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: verticalSpacingMedium),

                                    Text(
                                      'Doação feita em: $dataFormatada',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontFamily: 'Poppins',
                                        color: AppColors.cinzaClaro,
                                      ),
                                    ),
                                    SizedBox(height: verticalSpacingSmall / 4),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: verticalSpacingLarge * 2),
                        ],
                      ),
                    );
                  }
                  return Container();
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        height: 76,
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
          selectedItemColor: AppColors.verdeEscuro1,
          unselectedItemColor: Colors.grey,
          elevation: 0,
          selectedFontSize: 16,
          unselectedFontSize: 14,
          iconSize: 32,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 0 ? Icons.home : Icons.home_outlined,
              ),
              label: 'Início',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 1
                    ? Icons.volunteer_activism
                    : Icons.volunteer_activism_outlined,
              ),
              label: 'Doações',
            ),
            BottomNavigationBarItem(
              icon: Icon(
                _selectedIndex == 2 ? Icons.person : Icons.person_outline,
              ),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }

  Widget categoriaChip(String texto) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.laranjaClaro),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        texto,
        style: const TextStyle(
          color: AppColors.laranjaClaro,
          fontFamily: 'Poppins',
        ),
      ),
    );
  }
}
