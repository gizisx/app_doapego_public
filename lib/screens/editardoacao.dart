import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show File;
import 'package:image_picker/image_picker.dart';

class EditarDoacao extends StatefulWidget {
  const EditarDoacao({super.key});

  @override
  State<EditarDoacao> createState() => _EditarDoacaoState();
}

class _EditarDoacaoState extends State<EditarDoacao> {
  int _selectedIndex = 1;
  final spacing = 8.0;
  final TextEditingController nomeController = TextEditingController(
    text: 'Pelúcia de cabra',
  );
  List<String> categorias = ['Boneca'];
  List<String> todasCategorias = [
    'Boneca',
    '+10 anos',
    '+2 anos',
    'Pelúcia',
    'Carro',
    'Livro',
    'Quebra-cabeça',
  ];
  String? nomeErro;
  String? categoriaErro;
  String? imagemErro;

  // _mainImage pode ser String (URL) ou XFile (selecionado localmente/web)
  dynamic _mainImage;
  // maisFotosLinks pode conter String (URL) ou XFile (selecionado localmente/web)
  List<dynamic> maisFotosLinks = [];

  @override
  void initState() {
    super.initState();
    _mainImage = 'https://i.ebayimg.com/images/g/qvEAAOSwm15jtyYM/s-l1200.jpg';
    maisFotosLinks = [
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQJ1hLeR-ShTucI2meV7cDKBlsY0XxruIBRudhBYyNiPaVbsCGpd0HaB6ZbtKvoLaujfB0&usqp=CAU',
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRrv4O1FJ9r4GpmVbItcu_B1W3B7iIIc26UkWHYOg6_7I3WgcqYeNeeWGFyXrzHTVVo6rI&usqp=CAU',
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQWs3bi_57niGi73w0TNk0D-uVv5CZHms9E_UQEkgUk6wUWVqvMOGpfiki7HkZ3zyUema4&usqp=CAU',
    ];
  }

  final ImagePicker _picker = ImagePicker();

  Future<void> _selecionarImagemPrincipal() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() {
        _mainImage = pickedFile; // Armazena o XFile diretamente
      });
    }
  }

  Future<void> _adicionarMaisFotos(StateSetter dialogSetState) async {
    final List<XFile> pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles != null && pickedFiles.isNotEmpty) {
      dialogSetState(() {
        // Usa o setState do diálogo
        maisFotosLinks.addAll(pickedFiles); // Adiciona os XFiles diretamente
      });
    }
  }

  void _removerFotoNaLista(StateSetter dialogSetState, int index) {
    dialogSetState(() {
      // Usa o setState do diálogo
      maisFotosLinks.removeAt(index);
    });
  }

  Future<void> _trocarFotoNaLista(StateSetter dialogSetState, int index) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      dialogSetState(() {
        // Usa o setState do diálogo
        maisFotosLinks[index] = pickedFile; // Atualiza com o novo XFile
      });
    }
  }

  void _mostrarMaisFotosEditar(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        final screenWidth = MediaQuery.of(context).size.width;
        final buttonWidth = screenWidth * 0.4;

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(screenWidth * 0.04),
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter dialogSetState) {
              // Quantidade total de fotos (main + adicionais)
              final int totalFotos =
                  (_mainImage != null ? 1 : 0) + maisFotosLinks.length;

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: EdgeInsets.all(screenWidth * 0.04),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Mais fotos',
                      style: TextStyle(
                        fontSize: screenWidth * 0.06,
                        fontWeight: FontWeight.bold,
                        color: AppColors.verdeEscuro1,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    SizedBox(height: screenWidth * 0.06),

                    totalFotos == 0
                        ? Column(
                          children: [
                            const Text(
                              'Nenhuma foto disponível.',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: AppColors.cinzaEscuro,
                              ),
                            ),
                            SizedBox(height: screenWidth * 0.03),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.verdeClaro,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed:
                                  () => _adicionarMaisFotos(dialogSetState),
                              child: Text(
                                'Adicionar Fotos',
                                style: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: screenWidth * 0.04,
                                ),
                              ),
                            ),
                          ],
                        )
                        : Flexible(
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount:
                                totalFotos + 1, // +1 para botão adicionar
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: screenWidth * 0.02,
                                  mainAxisSpacing: screenWidth * 0.02,
                                  childAspectRatio: 1,
                                ),
                            itemBuilder: (context, index) {
                              // Botão adicionar fotos no final
                              if (index == totalFotos) {
                                return GestureDetector(
                                  onTap:
                                      () => _adicionarMaisFotos(dialogSetState),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.grey[200],
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: AppColors.cinzaClaro,
                                        width: 1,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.add_a_photo,
                                          size: screenWidth * 0.1,
                                          color: AppColors.cinzaClaro,
                                        ),
                                        Text(
                                          'Adicionar',
                                          style: TextStyle(
                                            fontSize: screenWidth * 0.035,
                                            color: AppColors.cinzaClaro,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }

                              // Se tiver mainImage, o índice 0 é ela
                              if (_mainImage != null) {
                                if (index == 0) {
                                  // Imagem principal
                                  return Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: _buildImage(
                                          _mainImage!,
                                          double.infinity,
                                        ),
                                      ),
                                      Positioned(
                                        bottom: screenWidth * 0.01,
                                        right: screenWidth * 0.01,
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: screenWidth * 0.025,
                                            vertical: screenWidth * 0.005,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color.fromARGB(
                                              255,
                                              43,
                                              42,
                                              42,
                                            ).withOpacity(0.8),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            'Principal',
                                            style: TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: screenWidth * 0.035,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        top: screenWidth * 0.01,
                                        right: screenWidth * 0.01,
                                        child: GestureDetector(
                                          onTap: () async {
                                            final XFile? nova = await _picker
                                                .pickImage(
                                                  source: ImageSource.gallery,
                                                );
                                            if (nova != null) {
                                              dialogSetState(() {
                                                setState(() {
                                                  _mainImage = nova;
                                                });
                                              });
                                            }
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: const Color.fromARGB(
                                                255,
                                                255,
                                                255,
                                                255,
                                              ).withOpacity(0.8),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            padding: EdgeInsets.all(
                                              screenWidth * 0.015,
                                            ),
                                            child: Icon(
                                              Icons.edit,
                                              size: screenWidth * 0.05,
                                              color: const Color.fromARGB(
                                                255,
                                                46,
                                                46,
                                                46,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: screenWidth * 0.01,
                                        left: screenWidth * 0.01,
                                        child: GestureDetector(
                                          onTap: () {
                                            dialogSetState(() {
                                              setState(() {
                                                // Excluir mainImage
                                                _mainImage = null;
                                                // Se tiver mais fotos na lista, promove a primeira a mainImage e remove ela da lista
                                                if (maisFotosLinks.isNotEmpty) {
                                                  _mainImage = maisFotosLinks
                                                      .removeAt(0);
                                                }
                                              });
                                            });
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: const Color.fromARGB(
                                                255,
                                                255,
                                                255,
                                                255,
                                              ).withOpacity(0.8),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            padding: EdgeInsets.all(
                                              screenWidth * 0.015,
                                            ),
                                            child: Icon(
                                              Icons.delete,
                                              size: screenWidth * 0.05,
                                              color: const Color.fromARGB(
                                                255,
                                                223,
                                                55,
                                                55,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                }

                                // Se não for o índice 0, acessa a lista de fotos adicionais
                                final indexAjustado = index - 1;
                                final foto = maisFotosLinks[indexAjustado];

                                return Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: _buildImage(foto, double.infinity),
                                    ),
                                    Positioned(
                                      top: screenWidth * 0.01,
                                      right: screenWidth * 0.01,
                                      child: GestureDetector(
                                        onTap:
                                            () => _trocarFotoNaLista(
                                              dialogSetState,
                                              indexAjustado,
                                            ),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: const Color.fromARGB(
                                              255,
                                              255,
                                              255,
                                              255,
                                            ).withOpacity(0.8),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),

                                          padding: EdgeInsets.all(
                                            screenWidth * 0.015,
                                          ),
                                          child: Icon(
                                            Icons.edit,
                                            size: screenWidth * 0.05,
                                            color: const Color.fromARGB(
                                              255,
                                              46,
                                              46,
                                              46,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: screenWidth * 0.01,
                                      left: screenWidth * 0.01,
                                      child: GestureDetector(
                                        onTap: () {
                                          dialogSetState(() {
                                            setState(() {
                                              maisFotosLinks.removeAt(
                                                indexAjustado,
                                              );
                                            });
                                          });
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: const Color.fromARGB(
                                              255,
                                              255,
                                              255,
                                              255,
                                            ).withOpacity(0.8),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),

                                          padding: EdgeInsets.all(
                                            screenWidth * 0.015,
                                          ),
                                          child: Icon(
                                            Icons.delete,
                                            size: screenWidth * 0.05,
                                            color: const Color.fromARGB(
                                              255,
                                              223,
                                              55,
                                              55,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              } else {
                                // Se não tiver mainImage, todas as fotos estão na lista
                                final foto = maisFotosLinks[index];

                                // Na ausência de mainImage, a primeira foto da lista vira principal visualmente (índice 0)
                                return Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: _buildImage(foto, double.infinity),
                                    ),
                                    if (index == 0)
                                      Positioned(
                                        bottom: screenWidth * 0.01,
                                        right: screenWidth * 0.01,
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: screenWidth * 0.025,
                                            vertical: screenWidth * 0.005,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.vermelhoClaro
                                                .withOpacity(0.8),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            'Principal',
                                            style: TextStyle(
                                              fontFamily: 'Poppins',
                                              fontSize: screenWidth * 0.035,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    Positioned(
                                      top: screenWidth * 0.01,
                                      right: screenWidth * 0.01,
                                      child: GestureDetector(
                                        onTap:
                                            () => _trocarFotoNaLista(
                                              dialogSetState,
                                              index,
                                            ),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: AppColors.laranjaClaro,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          padding: EdgeInsets.all(
                                            screenWidth * 0.015,
                                          ),
                                          child: Icon(
                                            Icons.edit,
                                            size: screenWidth * 0.05,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: screenWidth * 0.01,
                                      left: screenWidth * 0.01,
                                      child: GestureDetector(
                                        onTap: () {
                                          dialogSetState(() {
                                            setState(() {
                                              maisFotosLinks.removeAt(index);
                                            });
                                          });
                                        },
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: const Color.fromARGB(
                                              255,
                                              255,
                                              42,
                                              0,
                                            ).withOpacity(0.8),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),

                                          padding: EdgeInsets.all(
                                            screenWidth * 0.015,
                                          ),
                                          child: Icon(
                                            Icons.delete,
                                            size: screenWidth * 0.05,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              }
                            },
                          ),
                        ),

                    SizedBox(height: screenWidth * 0.03),

                    SizedBox(height: spacing + 4),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.vermelhoClaro,
                        padding: EdgeInsets.symmetric(
                          horizontal: spacing * 2,
                          vertical: spacing + 4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(spacing + 4),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const Text(
                        'Fechar',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildFotoComAcoes({
    required BuildContext context,
    required double screenWidth,
    required dynamic foto,
    required VoidCallback onEditar,
    required VoidCallback onExcluir,
    String? label,
  }) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: _buildImage(foto, double.infinity),
        ),
        Positioned(
          top: screenWidth * 0.01,
          right: screenWidth * 0.01,
          child: GestureDetector(
            onTap: onEditar,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.laranjaClaro,
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.all(screenWidth * 0.015),
              child: Icon(
                Icons.edit,
                size: screenWidth * 0.05,
                color: Colors.white,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: screenWidth * 0.01,
          left: screenWidth * 0.01,
          child: GestureDetector(
            onTap: onExcluir,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.8),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.all(screenWidth * 0.015),
              child: Icon(
                Icons.delete,
                size: screenWidth * 0.05,
                color: Colors.white,
              ),
            ),
          ),
        ),
        if (label != null)
          Positioned(
            bottom: screenWidth * 0.01,
            right: screenWidth * 0.01,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.02,
                vertical: screenWidth * 0.01,
              ),
              decoration: BoxDecoration(
                color: AppColors.verdeClaro,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontSize: screenWidth * 0.03,
                ),
              ),
            ),
          ),
      ],
    );
  }

  // Função _buildImage para lidar com diferentes tipos de imagem
  Widget _buildImage(dynamic foto, double size) {
    if (foto == null) {
      return Container(color: Colors.grey, width: size, height: size);
    }
    if (foto is String) {
      // URL remota
      return Image.network(foto, width: size, height: size, fit: BoxFit.cover);
    } else if (foto is XFile) {
      // Para web, XFile.path é uma blob URL, para mobile é um caminho de arquivo
      return kIsWeb
          ? Image.network(
            foto.path,
            width: size,
            height: size,
            fit: BoxFit.cover,
          )
          : Image.file(
            File(foto.path),
            width: size,
            height: size,
            fit: BoxFit.cover,
          );
    } else if (foto is File) {
      // Caso seja um File (comum em mobile após seleção)
      return Image.file(foto, width: size, height: size, fit: BoxFit.cover);
    }
    return Container(color: Colors.grey, width: size, height: size);
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _selectedIndex = index;
    });
    if (index == 0) {
      Navigator.pushNamed(context, '/home');
    } else if (index == 2) {
      Navigator.pushNamed(context, '/configuracoes');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = MediaQuery.of(context).size.width;
            final screenHeight = MediaQuery.of(context).size.height;
            final horizontalPadding = screenWidth * 0.04;
            final verticalSpacing = screenHeight * 0.02;
            final buttonWidth = screenWidth * 0.4;
            final maxContentWidth =
                screenWidth < 600 ? screenWidth * 0.95 : 550.0;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContentWidth),
                  child: Column(
                    children: [
                      SizedBox(height: verticalSpacing * 2),
                      Stack(
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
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
                        ],
                      ),
                      SizedBox(height: verticalSpacing * 1.5),
                      Center(
                        child: Text(
                          'Editar doação',
                          style: TextStyle(
                            fontSize: screenWidth * 0.08,
                            fontWeight: FontWeight.bold,
                            color: AppColors.verdeEscuro1,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                      SizedBox(height: verticalSpacing * 3),

                      // Card branco
                      Container(
                        padding: EdgeInsets.all(horizontalPadding),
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
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Center(
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color.fromARGB(
                                            255,
                                            79,
                                            79,
                                            79,
                                          ).withOpacity(0.50),
                                          blurRadius: 0,
                                          offset: Offset(
                                            screenWidth * 0.015,
                                            screenWidth * 0.015,
                                          ),
                                        ),
                                      ],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: GestureDetector(
                                      onTap:
                                          () =>
                                              _mostrarMaisFotosEditar(context),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child:
                                            _mainImage != null
                                                ? _buildImage(
                                                  _mainImage,
                                                  screenWidth * 0.5,
                                                )
                                                : Container(
                                                  // Fallback para quando não há imagem principal
                                                  color: Colors.grey[200],
                                                  width: screenWidth * 0.5,
                                                  height: screenWidth * 0.5,
                                                  child: Icon(
                                                    Icons.image,
                                                    size: screenWidth * 0.2,
                                                    color: AppColors.cinzaClaro,
                                                  ),
                                                ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    top: -screenWidth * 0.02,
                                    left: -screenWidth * 0.02,
                                    child: GestureDetector(
                                      onTap: _selecionarImagemPrincipal,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: AppColors.laranjaClaro,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        padding: EdgeInsets.all(
                                          screenWidth * 0.015,
                                        ),
                                        child: Icon(
                                          Icons.edit,
                                          size: screenWidth * 0.05,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: screenWidth * 0.02,
                                    left: screenWidth * 0.02,
                                    child: GestureDetector(
                                      onTap:
                                          () =>
                                              _mostrarMaisFotosEditar(context),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: screenWidth * 0.025,
                                          vertical: screenWidth * 0.01,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.black54,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Text(
                                          '+${maisFotosLinks.length} fotos',
                                          style: TextStyle(
                                            fontFamily: 'Poppins',
                                            color: Colors.white,
                                            fontSize: screenWidth * 0.035,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (imagemErro != null)
                              Padding(
                                padding: EdgeInsets.only(top: 8),
                                child: Text(
                                  imagemErro!,
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: screenWidth * 0.035,
                                  ),
                                ),
                              ),

                            SizedBox(height: verticalSpacing * 2),

                            Text(
                              'Nome do brinquedo',
                              style: TextStyle(
                                fontSize: screenWidth * 0.045,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Poppins',
                                color: AppColors.cinzaEscuro,
                              ),
                            ),
                            SizedBox(height: verticalSpacing * 0.5),
                            TextField(
                              controller: nomeController,
                              style: TextStyle(
                                color: AppColors.cinzaClaro,
                                fontSize: screenWidth * 0.04,
                                fontFamily: 'Poppins',
                              ),
                              decoration: InputDecoration(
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
                                  ),
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: horizontalPadding,
                                  vertical: verticalSpacing * 0.75,
                                ),
                              ),
                              cursorColor: AppColors.cinzaEscuro,
                            ),
                            if (nomeErro != null)
                              Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Text(
                                  nomeErro!,
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: screenWidth * 0.035,
                                  ),
                                ),
                              ),

                            SizedBox(height: verticalSpacing),

                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Categoria do brinquedo',
                                  style: TextStyle(
                                    fontSize: screenWidth * 0.045,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Poppins',
                                    color: AppColors.cinzaEscuro,
                                  ),
                                ),
                                SizedBox(height: verticalSpacing * 0.5),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: horizontalPadding * 0.75,
                                    vertical: verticalSpacing * 0.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border.all(
                                      color: AppColors.cinzaClaro,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: Row(
                                            children:
                                                categorias
                                                    .map(
                                                      (categoria) => Container(
                                                        margin: EdgeInsets.only(
                                                          right:
                                                              screenWidth *
                                                              0.02,
                                                        ),
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal:
                                                                  screenWidth *
                                                                  0.03,
                                                              vertical:
                                                                  screenWidth *
                                                                  0.015,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                10,
                                                              ),
                                                          border: Border.all(
                                                            color:
                                                                AppColors
                                                                    .laranjaClaro,
                                                          ),
                                                        ),
                                                        child: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: [
                                                            Text(
                                                              categoria,
                                                              style: TextStyle(
                                                                fontFamily:
                                                                    'Poppins',
                                                                color:
                                                                    AppColors
                                                                        .laranjaClaro,
                                                                fontSize:
                                                                    screenWidth *
                                                                    0.035,
                                                              ),
                                                            ),
                                                            SizedBox(
                                                              width:
                                                                  screenWidth *
                                                                  0.01,
                                                            ),
                                                            GestureDetector(
                                                              onTap: () {
                                                                setState(() {
                                                                  categorias
                                                                      .remove(
                                                                        categoria,
                                                                      );
                                                                });
                                                              },
                                                              child: Icon(
                                                                Icons.close,
                                                                size:
                                                                    screenWidth *
                                                                    0.04,
                                                                color:
                                                                    AppColors
                                                                        .laranjaClaro,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    )
                                                    .toList(),
                                          ),
                                        ),
                                      ),
                                      DropdownButton<String>(
                                        dropdownColor: Colors.white,
                                        icon: Icon(
                                          Icons.arrow_drop_down,
                                          color: AppColors.cinzaClaro,
                                          size: screenWidth * 0.06,
                                        ),
                                        underline: const SizedBox.shrink(),
                                        hint:
                                            categorias
                                                    .isEmpty // Mostra um hint se não houver categorias selecionadas
                                                ? Text(
                                                  'Selecione uma categoria',
                                                  style: TextStyle(
                                                    fontFamily: 'Poppins',
                                                    fontSize:
                                                        screenWidth * 0.04,
                                                    color: AppColors.cinzaClaro,
                                                  ),
                                                )
                                                : null,
                                        value:
                                            null, // Definir como null para sempre mostrar o hint/primeiro item selecionável
                                        items:
                                            todasCategorias
                                                .where(
                                                  (cat) =>
                                                      !categorias.contains(cat),
                                                )
                                                .map((categoria) {
                                                  return DropdownMenuItem<
                                                    String
                                                  >(
                                                    value: categoria,
                                                    child: Text(
                                                      categoria,
                                                      style: TextStyle(
                                                        fontFamily: 'Poppins',
                                                        fontSize:
                                                            screenWidth * 0.04,
                                                      ),
                                                    ),
                                                  );
                                                })
                                                .toList(),
                                        onChanged: (value) {
                                          if (value != null) {
                                            if (categorias.isNotEmpty) {
                                              showDialog(
                                                context: context,
                                                builder: (context) {
                                                  return Dialog(
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            20,
                                                          ),
                                                    ),
                                                    backgroundColor:
                                                        Colors.white,
                                                    child: Padding(
                                                      padding: EdgeInsets.all(
                                                        horizontalPadding,
                                                      ),
                                                      child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Text(
                                                            'Só pode escolher uma categoria',
                                                            style: TextStyle(
                                                              fontSize:
                                                                  screenWidth *
                                                                  0.045,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              fontFamily:
                                                                  'Poppins',
                                                              color:
                                                                  AppColors
                                                                      .verdeEscuro1,
                                                            ),
                                                          ),
                                                          SizedBox(
                                                            height:
                                                                verticalSpacing,
                                                          ),
                                                          ElevatedButton(
                                                            style: ElevatedButton.styleFrom(
                                                              backgroundColor:
                                                                  AppColors
                                                                      .verdeClaro,
                                                              shape: RoundedRectangleBorder(
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      12,
                                                                    ),
                                                              ),
                                                            ),
                                                            onPressed:
                                                                () =>
                                                                    Navigator.pop(
                                                                      context,
                                                                    ),
                                                            child: Text(
                                                              'OK',
                                                              style: TextStyle(
                                                                fontFamily:
                                                                    'Poppins',
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                },
                                              );
                                            } else {
                                              setState(() {
                                                categorias.add(value);
                                              });
                                            }
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (categoriaErro != null)
                              Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Text(
                                  categoriaErro!,
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: screenWidth * 0.035,
                                  ),
                                ),
                              ),

                            SizedBox(height: verticalSpacing * 2),
                          ],
                        ),
                      ),

                      // Botão ALTERAR
                      SizedBox(height: 32),
                      SizedBox(
                        width: buttonWidth,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              nomeErro = null;
                              categoriaErro = null;
                              imagemErro = null;

                              // Nome do brinquedo
                              String nome = nomeController.text.trim();
                              if (nome.isEmpty) {
                                nomeErro = 'O nome do brinquedo é obrigatório.';
                              } else if (nome.length < 3) {
                                nomeErro = 'O nome é muito curto.';
                              } else if (nome.length > 50) {
                                nomeErro = 'O nome é muito longo.';
                              } else if (RegExp(r'^[0-9]+$').hasMatch(nome)) {
                                nomeErro = 'Use letras no nome do brinquedo.';
                              }

                              // Categoria
                              if (categorias.isEmpty) {
                                categoriaErro = 'Selecione uma categoria.';
                              }

                              // Imagem principal
                              if (_mainImage == null) {
                                imagemErro = 'Adicione uma imagem principal.';
                              }

                              if (nomeErro == null &&
                                  categoriaErro == null &&
                                  imagemErro == null) {
                                // Aqui você pode chamar a função de salvar, ex:
                                // salvarDoacao();
                                showDialog(
                                  context: context,
                                  builder: (BuildContext context) {
                                    return Dialog(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Padding(
                                        padding: EdgeInsets.all(
                                          screenWidth * 0.05,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.check_circle_outline,
                                              size: screenWidth * 0.15,
                                              color: AppColors.verdeClaro,
                                            ),
                                            SizedBox(
                                              height: screenWidth * 0.04,
                                            ),
                                            Text(
                                              'Doação atualizada com sucesso!',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontFamily: 'Poppins',
                                                fontSize: screenWidth * 0.045,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.verdeEscuro1,
                                              ),
                                            ),
                                            SizedBox(
                                              height: screenWidth * 0.05,
                                            ),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    AppColors.verdeClaro,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                              ),
                                              onPressed: () {
                                                Navigator.of(context).pop();
                                              },
                                              child: Text(
                                                'OK',
                                                style: TextStyle(
                                                  fontFamily: 'Poppins',
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.vermelhoEscuro1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding:
                                EdgeInsets
                                    .zero, // remove padding extra que desalinhar o texto
                          ),
                          child: Center(
                            // garante que o texto fique no meio
                            child: Text(
                              'ALTERAR',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.white,
                                fontSize: screenWidth * 0.05,
                              ),
                            ),
                          ),
                        ),
                      ),

                      SizedBox(height: verticalSpacing * 3),
                    ],
                  ),
                ),
              ),
            );
          },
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
}
