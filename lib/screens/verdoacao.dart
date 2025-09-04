import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:app_doapego/widgets/custom_popup.dart';

class DonationData {
  final String title;
  final String ong;
  final String status;
  final String donationDate;
  final List<String> imageUrls;
  final List<String> categories;

  DonationData({
    required this.title,
    required this.ong,
    required this.status,
    required this.donationDate,
    required this.imageUrls,
    required this.categories,
  });
}

class VerDoacao extends StatefulWidget {
  const VerDoacao({super.key});

  @override
  State<VerDoacao> createState() => _VerDoacaoPageState();
}

class _VerDoacaoPageState extends State<VerDoacao> {
  int _selectedIndex = 1;
  late Future<DonationData> _donationData;

  final List<String> maisFotosLinks = [
    'https://i.ebayimg.com/images/g/qvEAAOSwm15jtyYM/s-l1200.jpg',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQJ1hLeR-ShTucI2meV7cDKBlsY0XxruIBRudhBYjNiPaVbsCGpd0HaB6ZbtKvoLaujfB0&usqp=CAU',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRrv4O1FJ9r4GpmVbItcu_B1W3B7iIIc26UkWHYOg6_7I3WgcqYeNeeWGFyXrzHTVVo6rI&usqp=CAU',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQWs3bi_57niGi73w0TNk0D-uVv5CZHms9E_UQEkgUk6wUWVqvMOGpfiki7HkZ3zyUema4&usqp=CAU',
  ];

  @override
  void initState() {
    super.initState();
    _donationData = _fetchDonationData();
  }

  Future<DonationData> _fetchDonationData() async {
    await Future.delayed(const Duration(seconds: 2));

    // --- DESCOMENTE UMA DAS LINHAS ABAIXO PARA SIMULAR DIFERENTES CENÁRIOS DE ERRO ---
    // throw Exception('Erro de conexão: Verifique sua internet.');
    // throw Exception('Doação não encontrada. Pode ter sido removida ou o link está incorreto.');
    // throw Exception('Ocorreu um erro inesperado ao carregar a doação. Tente novamente mais tarde.');

    return DonationData(
      title: '"Pelúcia de cabra"',
      ong: 'Criança esperança e prosperidade',
      status: 'Aguardando aprovação',
      donationDate: '22/03/2021',
      imageUrls: maisFotosLinks,
      categories: ['Boneca'],
    );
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

  void _mostrarMaisFotos(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final dialogPadding = screenWidth * 0.04;
    final borderRadius = 20.0;
    final spacing = 8.0;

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
                    SizedBox(height: 2),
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
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: spacing,
                      mainAxisSpacing: spacing,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children:
                          maisFotosLinks.map((link) {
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
                      shape: BoxShape.rectangle,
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

  Future<void> _deleteDoacao(String doacaoId) async {
    bool confirmed =
        await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder:
              (_) => CustomPopup(
                title: "Atenção!",
                message: "Você tem certeza que deseja remover essa doação?",
                type: PopupType.warning,
                onCancel: () => Navigator.of(context).pop(false),
                onConfirm: () => Navigator.of(context).pop(true),
              ),
        ) ??
        false;

    if (!confirmed) return;

    try {
      // Lógica de remoção (temporária)
      await Future.delayed(const Duration(milliseconds: 300));

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder:
            (_) => CustomPopup(
              title: "Sucesso!",
              message: "Doação removida com sucesso.",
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
    } catch (error) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (_) => CustomPopup(
              title: "Erro!",
              message: "Erro ao remover a doação. Tente novamente.",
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
    final verticalSpacingSmall = (screenHeight * 0.005).clamp(
      4.0,
      8.0,
    ); // Bem compacto

    // Removido imageSize e clampedImageSize daqui para um ajuste mais dinâmico com FittedBox
    // final imageSize = screenWidth * 0.5;
    // final clampedImageSize = imageSize.clamp(150.0, 300.0);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Seção fixa no topo (seta e logo)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Column(
                children: [
                  SizedBox(height: verticalSpacingLarge),
                  Stack(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: AppColors.cinzaEscuro3,
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                      Center(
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
                    ],
                  ),
                  SizedBox(height: verticalSpacingLarge * 1.5),
                ],
              ),
            ),

            // Conteúdo principal rolável (o quadrado da doação)
            Expanded(
              child: FutureBuilder<DonationData>(
                future: _donationData,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(
                        color: AppColors.laranjaClaro,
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
                                _donationData = _fetchDonationData();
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
                                  // Alterado de Stack para Column para melhor fluxo
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Align(
                                          alignment: Alignment.topCenter,
                                          child: GestureDetector(
                                            onTap: () {
                                              _mostrarMaisFotos(
                                                context,
                                              ); // mostra todas as fotos
                                            },
                                            child: Container(
                                              margin: const EdgeInsets.only(
                                                bottom: 16.0,
                                              ), // Ajuste o valor aqui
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
                                              Container(
                                                width: 42,
                                                height: 42,
                                                margin: const EdgeInsets.only(
                                                  top: 4,
                                                  right: 4,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.laranjaClaro,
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
                                                  icon: const Icon(
                                                    Icons.edit,
                                                    color: Colors.white,
                                                    size: 18,
                                                  ),
                                                  padding: EdgeInsets.zero,
                                                  constraints:
                                                      const BoxConstraints(),
                                                  onPressed: () {
                                                    Navigator.pushNamed(
                                                      context,
                                                      '/editardoacao',
                                                    );
                                                  },
                                                ),
                                              ),
                                              const SizedBox(height: 10),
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
                                                  icon: const Icon(
                                                    Icons.delete,
                                                    color: Colors.red,
                                                    size: 18,
                                                  ),
                                                  padding: EdgeInsets.zero,
                                                  constraints:
                                                      const BoxConstraints(),
                                                  onPressed:
                                                      () => _deleteDoacao(
                                                        "dummy_id",
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        // Botão de "+fotos" no canto inferior esquerdo da imagem
                                        Positioned(
                                          top: screenWidth * 0.4 - 32,
                                          left:
                                              (screenWidth -
                                                      (screenWidth * 0.6)) /
                                                  2 +
                                              12,
                                          child: GestureDetector(
                                            onTap: () {
                                              _mostrarMaisFotos(context);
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
                                                '+${donation.imageUrls.length - 1} fotos',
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

                                    // ESPAÇAMENTO AJUSTADO AQUI
                                    SizedBox(height: verticalSpacingMedium + 2),

                                    Text(
                                      donation.title,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Poppins',
                                        color: AppColors.cinzaEscuro,
                                      ),
                                    ),
                                    // ESPAÇAMENTO AJUSTADO AQUI
                                    SizedBox(height: verticalSpacingSmall),

                                    Wrap(
                                      alignment: WrapAlignment.center,
                                      spacing: 8,
                                      runSpacing: 8,
                                      children:
                                          donation.categories
                                              .map((cat) => categoriaChip(cat))
                                              .toList(),
                                    ),
                                    // ESPAÇAMENTO AJUSTADO AQUI
                                    SizedBox(height: verticalSpacingMedium),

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
                                                TextSpan(text: donation.ong),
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
                                              Navigator.pushNamed(
                                                context,
                                                '/detalhesong',
                                              );
                                            },

                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
                                        ),
                                      ],
                                    ),

                                    // ESPAÇAMENTO AJUSTADO AQUI (entre ONG e Status)
                                    SizedBox(height: verticalSpacingSmall),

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
                                                TextSpan(text: donation.status),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    // ESPAÇAMENTO AJUSTADO AQUI
                                    SizedBox(height: verticalSpacingMedium),

                                    Text(
                                      'Doação feita em: ${donation.donationDate}',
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
