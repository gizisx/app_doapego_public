import 'package:app_doapego/screens/home.dart';
import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io'; // Apenas para iOS, Android, Desktop
import 'package:flutter/foundation.dart'
    show Uint8List, kIsWeb; // Import para checar se é web
import 'package:dotted_border/dotted_border.dart';
import 'package:app_doapego/utils/custom_bottom_navbar.dart';

class Doar extends StatefulWidget {
  const Doar({super.key});

  @override
  State<Doar> createState() => _CriarDoacaoPageState();
}

class _CriarDoacaoPageState extends State<Doar> {
  final _formKey = GlobalKey<FormState>();

  int _selectedIndex = 1;
  final TextEditingController nomeController = TextEditingController();
  String? ongSelecionada = 'Brinquedos do Bem';

  // Alterado para armazenar os bytes da imagem para compatibilidade web
  Uint8List? _imagemBytes;

  // Variáveis para armazenar mensagens de erro dos campos sem validator do Form
  String? imagemErro;
  bool _showCategoriaError = false;

  List<String> categorias = [];
  List<String> todasCategorias = [
    'Boneca',
    '+10 anos',
    '+2 anos',
    'Pelúcia',
    'Carro',
  ];
  List<String> ongs = ['Brinquedos do Bem', 'ONG Alegria', 'Criança Feliz'];
  String? categoriaSelecionada;

  Future<void> _selecionarImagem() async {
    final ImagePicker picker = ImagePicker();
    final XFile? imagem = await picker.pickImage(source: ImageSource.gallery);
    if (imagem != null) {
      if (kIsWeb) {
        // Para web, leia a imagem como bytes
        final bytes = await imagem.readAsBytes();
        setState(() {
          _imagemBytes = bytes;
          imagemErro = null; // limpa erro ao selecionar imagem
        });
      } else {
        // Para mobile/desktop, use File
        setState(() {
          // Não precisamos mais zerar _imagemBytes, apenas sobrescrevê-lo
          _imagemBytes =
              File(imagem.path).readAsBytesSync(); // Lê os bytes do arquivo
          imagemErro = null;
        });
      }
    }
  }

  List<XFile> maisFotosLinks = [];

  Future<void> _adicionarMaisFotos() async {
    final ImagePicker picker = ImagePicker();
    final XFile? novaImagem = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (novaImagem != null) {
      setState(() {
        maisFotosLinks.add(novaImagem);
      });
    }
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

  void _validarEEnviar() {
    // 1. Ativa a exibição dos erros customizados antes de validar
    setState(() {
      _showCategoriaError = true; // Ativa a exibição do erro da categoria
      imagemErro =
          _imagemBytes != null
              ? null
              : 'Por favor, selecione uma imagem.'; // Define o erro da imagem
    });

    // 2. Valida os TextFormField (nome do brinquedo, ONG)
    final isFormValid = _formKey.currentState?.validate() ?? false;

    // 3. Valida a categoria (se está vazia ou não)
    final isCategoriaSelected = categorias.isNotEmpty;

    // 4. Valida a imagem (se _imagemBytes não é nulo)
    final isImageSelected = _imagemBytes != null;

    // Verifica todas as condições para prosseguir com a doação
    if (isFormValid && isCategoriaSelected && isImageSelected) {
      // Todas as validações passaram!
      // AQUI é onde você colocaria a lógica para salvar/enviar os dados da doação para o backend.
      // Exemplo: _enviarDadosParaServidor();

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            backgroundColor: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Doação realizada!',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.verdeClaro,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Sua doação foi registrada com sucesso.\nAguarde a aprovação.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 16,
                      color: AppColors.cinzaEscuro,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.verdeClaro,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 2,
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (context) => Home()),
                          (Route<dynamic> route) => false,
                        );
                      },
                      child: const Text(
                        'OK',
                        style: TextStyle(
                          fontFamily: 'Poppins',
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } else {}
  }

  @override
  Widget build(BuildContext context) {
    final OutlineInputBorder defaultOutlineInputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.cinzaClaro),
    );
    final screenWidget = MediaQuery.of(context).size.width;
    final buttonWidth = screenWidget * 0.40;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),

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

              const SizedBox(height: 40),

              Form(
                key: _formKey,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: _selecionarImagem,
                            child:
                                _imagemBytes != null
                                    ? Container(
                                      width: 152,
                                      height: 152,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: AppColors.cinzaClaro,
                                          width: 2,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.memory(
                                          _imagemBytes!,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    )
                                    : DottedBorder(
                                      color: Colors.grey.shade400,
                                      dashPattern: const [8, 4],
                                      borderType: BorderType.RRect,
                                      radius: const Radius.circular(16),
                                      strokeWidth: 2,
                                      child: Container(
                                        width: 152,
                                        height: 152,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.add_a_photo_outlined,
                                          size: 40,
                                          color: AppColors.cinzaClaro,
                                        ),
                                      ),
                                    ),
                          ),

                          const SizedBox(height: 8),

                          if (imagemErro != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                imagemErro!,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 16,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            // Imagem principal
                            if (_imagemBytes != null)
                              Stack(
                                children: [
                                  // Imagem principal
                                  Container(
                                    margin: const EdgeInsets.only(right: 12),
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      image: DecorationImage(
                                        image: MemoryImage(_imagemBytes!),
                                        fit: BoxFit.cover,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.withOpacity(0.4),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Botão editar
                                  Positioned(
                                    top: 6,
                                    left: 6,
                                    child: Container(
                                      width: 24,
                                      height: 24,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white,
                                      ),
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(
                                          Icons.edit,
                                          size: 16,
                                          color: Colors.black,
                                        ),
                                        onPressed: _selecionarImagem,
                                      ),
                                    ),
                                  ),

                                  // Botão excluir (alinhado com o botão editar)
                                  Positioned(
                                    top: 6,
                                    right: 16,
                                    child: Container(
                                      width: 24,
                                      height: 24,
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white,
                                      ),
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(
                                          Icons.close,
                                          size: 16,
                                          color: Colors.red,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _imagemBytes = null;
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                            // Imagens adicionais
                            ...maisFotosLinks.map((foto) {
                              return FutureBuilder<Uint8List>(
                                future: foto.readAsBytes(),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                          ConnectionState.done &&
                                      snapshot.hasData) {
                                    return Stack(
                                      children: [
                                        Container(
                                          margin: const EdgeInsets.only(
                                            right: 12,
                                          ),
                                          width: 100,
                                          height: 100,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                            image: DecorationImage(
                                              image: MemoryImage(
                                                snapshot.data!,
                                              ),
                                              fit: BoxFit.cover,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey.withOpacity(
                                                  0.4,
                                                ),
                                                blurRadius: 6,
                                                offset: const Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Positioned(
                                          top: 6,
                                          right: 16,
                                          child: Container(
                                            width: 24,
                                            height: 24,
                                            decoration: const BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Colors.white,
                                            ),
                                            child: IconButton(
                                              padding: EdgeInsets.zero,
                                              icon: const Icon(
                                                Icons.close,
                                                size: 16,
                                                color: Colors.red,
                                              ),
                                              onPressed: () {
                                                setState(() {
                                                  maisFotosLinks.remove(foto);
                                                });
                                              },
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  } else {
                                    return const SizedBox(
                                      width: 100,
                                      height: 100,
                                      child: Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                  }
                                },
                              );
                            }),

                            // Botão adicionar imagem (pequeno, quadrado, borda cinza)
                            GestureDetector(
                              onTap: _adicionarMaisFotos,
                              child: Container(
                                width: 80,
                                height: 80,
                                margin: const EdgeInsets.only(right: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey,
                                    width: 1.5,
                                  ),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.add,
                                    size: 28,
                                    color: AppColors.cinzaClaro,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Nome do brinquedo
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Nome do brinquedo',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                              color: AppColors.cinzaEscuro,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: nomeController,
                            decoration: InputDecoration(
                              hintStyle: const TextStyle(
                                color: AppColors.cinzaEscuro2,
                                fontFamily: 'Poppins',
                              ),
                              errorStyle: const TextStyle(
                                color: Colors.red,
                                fontSize: 16.0,
                              ),
                              border: defaultOutlineInputBorder,
                              enabledBorder: defaultOutlineInputBorder,
                              focusedBorder: defaultOutlineInputBorder,
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                            ),
                            style: const TextStyle(
                              fontSize: 16,
                              fontFamily: 'Poppins',
                              color: AppColors.cinzaEscuro2,
                            ),
                            cursorColor: AppColors.cinzaEscuro,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Por favor, insira o nome do brinquedo.';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Categoria do brinquedo
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Categoria do brinquedo',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                              color: AppColors.cinzaEscuro,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: AppColors.cinzaClaro),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children:
                                          categorias.map((categoria) {
                                            return Container(
                                              margin: const EdgeInsets.only(
                                                right: 8,
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                  color: AppColors.laranjaClaro,
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    categoria,
                                                    style: const TextStyle(
                                                      fontFamily: 'Poppins',
                                                      fontSize: 14,
                                                      color:
                                                          AppColors
                                                              .laranjaClaro,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  GestureDetector(
                                                    onTap: () {
                                                      setState(() {
                                                        categorias.remove(
                                                          categoria,
                                                        );
                                                        if (categorias
                                                                .isEmpty &&
                                                            _showCategoriaError) {
                                                          _showCategoriaError =
                                                              true;
                                                        }
                                                      });
                                                    },
                                                    child: const Icon(
                                                      Icons.close,
                                                      size: 16,
                                                      color:
                                                          AppColors
                                                              .laranjaClaro,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          }).toList(),
                                    ),
                                  ),
                                ),
                                DropdownButton<String>(
                                  dropdownColor: Colors.white,
                                  icon: const Icon(
                                    Icons.arrow_drop_down,
                                    color: AppColors.cinzaClaro,
                                    size: 24,
                                  ),
                                  underline: const SizedBox.shrink(),
                                  hint: const SizedBox.shrink(),
                                  value: null,
                                  items:
                                      todasCategorias
                                          .where(
                                            (cat) => !categorias.contains(cat),
                                          )
                                          .map((categoria) {
                                            return DropdownMenuItem<String>(
                                              value: categoria,
                                              child: Text(
                                                categoria,
                                                style: const TextStyle(
                                                  fontFamily: 'Poppins',
                                                  fontSize: 14,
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
                                                    BorderRadius.circular(16),
                                              ),
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                  24,
                                                ),
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    const Text(
                                                      'Atenção!',
                                                      style: TextStyle(
                                                        fontFamily: 'Poppins',
                                                        fontSize: 24,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            AppColors
                                                                .vermelhoClaro,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 16),
                                                    const Text(
                                                      'Você só pode escolher uma categoria!',
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: TextStyle(
                                                        fontFamily: 'Poppins',
                                                        fontSize: 16,
                                                        color:
                                                            AppColors
                                                                .cinzaEscuro,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 24),
                                                    ElevatedButton(
                                                      onPressed:
                                                          () =>
                                                              Navigator.of(
                                                                context,
                                                              ).pop(),
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor:
                                                            AppColors
                                                                .verdeClaro,
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                16,
                                                              ),
                                                        ),
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              vertical: 16,
                                                            ),
                                                      ),
                                                      child: const Text(
                                                        'OK',
                                                        style: TextStyle(
                                                          fontFamily: 'Poppins',
                                                          fontSize: 16,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.white,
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
                                          _showCategoriaError = false;
                                        });
                                      }
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),

                          if (categorias.isEmpty && _showCategoriaError)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 16.0),
                                  child: const Text(
                                    'Por favor, selecione uma categoria.',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // ONG
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Qual ONG deseja doar?',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                              color: AppColors.cinzaEscuro,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width:
                                double
                                    .infinity, // largura igual aos outros campos
                            child: DropdownButtonFormField<String>(
                              dropdownColor: Colors.white,
                              value: ongSelecionada,
                              hint: const Text(
                                'Selecione uma ONG',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: 'Poppins',
                                  color:
                                      AppColors
                                          .cinzaClaro, // hint continua cinzaClaro
                                ),
                              ),
                              isExpanded:
                                  true, // garante que a seta e o texto fiquem alinhados
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                border: defaultOutlineInputBorder,
                                enabledBorder: defaultOutlineInputBorder,
                                focusedBorder: defaultOutlineInputBorder,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                              ),
                              style: const TextStyle(
                                color:
                                    AppColors
                                        .cinzaClaro, // texto selecionado cinzaClaro
                                fontFamily: 'Poppins',
                                fontSize: 16,
                              ),
                              items:
                                  ongs.map((String ong) {
                                    return DropdownMenuItem<String>(
                                      value: ong,
                                      child: Text(
                                        ong,
                                        style: const TextStyle(
                                          color:
                                              AppColors
                                                  .cinzaEscuro2, // itens da lista cinzaClaro
                                          fontFamily: 'Poppins',
                                          fontSize: 16,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  ongSelecionada = value;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Por favor, selecione uma ONG.';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              Text(
                'Cada brinquedo doado é um sorriso garantido.\nVocê faz a diferença!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.cinzaClaro,
                  fontFamily: 'Poppins',
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 40),
              SizedBox(
                width: buttonWidth,
                height: 52,
                child: ElevatedButton(
                  onPressed: _validarEEnviar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.vermelhoEscuro1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(40),
                    ),
                    padding: EdgeInsets.zero, // garante alinhamento vertical
                    elevation: 2,
                  ),
                  child: const Center(
                    // força centralização
                    child: Text(
                      'DOAR',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                        fontSize: 24, // reduzi para caber melhor em 48px
                        color: Colors.white,
                        height: 1.2, // evita corte no topo/baixo
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}
