import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show File;
import 'package:image_picker/image_picker.dart';
import 'package:app_doapego/widgets/custom_popup.dart';
import 'package:http/http.dart' as http;
import '../config.dart';
import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:typed_data';
import 'package:collection/collection.dart';
import 'package:app_doapego/services/authservice.dart';

class EditarDoacao extends StatefulWidget {
  final int doacaoId;
  final int usuarioId;
  final dynamic ongSelecionada;
  final dynamic enderecoOngSelecionado;

  const EditarDoacao({
    Key? key,
    required this.doacaoId,
    required this.usuarioId,
    required this.ongSelecionada,
    required this.enderecoOngSelecionado,
  }) : super(key: key);

  @override
  State<EditarDoacao> createState() => _EditarDoacaoState();
}

class _EditarDoacaoState extends State<EditarDoacao> {
  int _selectedIndex = 1;
  final spacing = 8.0;
  String? imagemErro;
  String? nomeErro;
  String? categoriaErro;
  final _formKey = GlobalKey<FormState>();

  int? _mainImageId;
  List<int> maisFotosIds = [];

  DateTime? dataSelecionada;
  String? statusSelecionado;
  String? dataDoacaoOriginal;
  String? statusOriginal;
  int? ongIdOriginal;
  String? ongNomeOriginal;
  String? usuarioNomeOriginal;
  String? usuarioEmailOriginal;

  // Fotos
  List<dynamic> novasFotos = [];
  List<Map<String, dynamic>> fotosParaRemover = [];
  Uint8List? _mainImageBytes;

  final TextEditingController nomeController = TextEditingController();

  Map<String, dynamic>? categoriaSelecionada;
  List<Map<String, dynamic>> todasCategorias = [];
  List<String> categorias = [];

  String? _mainImage;
  List<String> maisFotosLinks = [];

  int? usuarioId; // permite ser null temporariamente
  late final dynamic ongSelecionada;
  late final dynamic enderecoOngSelecionado;

  @override
  void initState() {
    super.initState();

    // Inicializa variáveis do widget (uma única vez)
    usuarioId = widget.usuarioId;
    ongSelecionada = widget.ongSelecionada;
    enderecoOngSelecionado = widget.enderecoOngSelecionado;

    _init(); // carrega categorias, doação e usuário

    // Inicializa data e status se já existirem
    if (dataDoacaoOriginal != null && dataDoacaoOriginal!.isNotEmpty) {
      dataSelecionada = DateTime.tryParse(dataDoacaoOriginal!);
    }

    statusSelecionado = statusOriginal;
  }

  Future<void> _init() async {
    usuarioId ??= await AuthService.getUserId();
    print('usuarioId após AuthService: $usuarioId');

    await _loadCategorias();
    await loadDoacao();
    setState(() {}); // atualiza a UI
  }

  bool validarCampos() {
    setState(() {
      nomeErro = null;
      categoriaErro = null;
      imagemErro = null;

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

      if (categorias.isEmpty) {
        categoriaErro = 'Selecione uma categoria.';
      }

      if (_mainImage == null) {
        imagemErro = 'Adicione uma imagem principal.';
      }
    });

    return nomeErro == null && categoriaErro == null && imagemErro == null;
  }

  Future<void> loadDoacao() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/doacoes/${widget.doacaoId}'),
      );

      if (response.statusCode != 200) {
        print("Erro ao carregar doação: ${response.statusCode}");
        return;
      }

      final Map<String, dynamic> doacao = jsonDecode(response.body);

      print('=== DEBUG DOAÇÃO ===');
      print('Doacao recebida do backend: $doacao');
      print('usuarioId do backend (não será usado): ${doacao["usuarioId"]}');
      print('====================');

      setState(() {
        // Nome
        nomeController.text = doacao["nome"] ?? "";

        // Data e status
        dataDoacaoOriginal = doacao["dataDoacao"];
        statusOriginal = doacao["status"];
        if (dataDoacaoOriginal != null && dataDoacaoOriginal!.isNotEmpty) {
          dataSelecionada = DateTime.tryParse(dataDoacaoOriginal!);
        }
        statusSelecionado = statusOriginal;

        // ONG e usuário (mantemos o usuarioId do AuthService)
        ongIdOriginal = doacao["ongId"] as int?;
        ongNomeOriginal = doacao["ongNome"];
        usuarioNomeOriginal = doacao["usuarioNome"];
        usuarioEmailOriginal = doacao["usuarioEmail"];

        // Categoria
        final nomeCategoria = doacao["categoriaDoacao"] as String?;
        categoriaSelecionada = todasCategorias.firstWhereOrNull(
          (cat) => cat["nome"] == nomeCategoria,
        );
        categorias = nomeCategoria != null ? [nomeCategoria] : [];

        // Fotos
        final arquivos = doacao["arquivosDoacao"] as List<dynamic>?;

        if (arquivos != null && arquivos.isNotEmpty) {
          _mainImageId = arquivos[0]["id"] as int?;
          _mainImage = arquivos[0]["link"] as String?;

          if (arquivos.length > 1) {
            final outras = arquivos.skip(1).toList();
            maisFotosIds = outras.map((a) => a["id"] as int).toList();
            maisFotosLinks = outras.map((a) => a["link"] as String).toList();
          } else {
            maisFotosIds = [];
            maisFotosLinks = [];
          }
        } else {
          _mainImageId = null;
          _mainImage = null;
          maisFotosIds = [];
          maisFotosLinks = [];
        }
      });
    } catch (e) {
      print("Erro ao carregar doação: $e");
    }
  }

  Future<void> _loadCategorias() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/categorias-doacao'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body) as Map<String, dynamic>;

        final dataList =
            (responseData['items'] as List?) ??
            []; // pega a lista dentro de "items"

        setState(() {
          todasCategorias =
              dataList.map((cat) => cat as Map<String, dynamic>).toList();
        });
      } else {
        print('Erro ao carregar categorias: ${response.statusCode}');
      }
    } catch (e) {
      print('Erro ao carregar categorias: $e');
    }
  }

  // 🔹 Para adicionar NOVAS fotos (que serão enviadas ao backend)
Future<void> _adicionarNovasFotos() async {
  final List<XFile> pickedFiles = await _picker.pickMultiImage();
  if (pickedFiles.isNotEmpty) {
    setState(() {
      novasFotos.addAll(pickedFiles);
    });
  }
}

// 🔹 Para remover foto existente (marcar para remoção)
void _removerFotoExistente(int index) {
  setState(() {
    if (_mainImageId != null && index == 0) {
      // Remove foto principal
      fotosParaRemover.add({
        "id": _mainImageId!,
        "link": _mainImage
      });
      _mainImage = null;
      _mainImageId = null;
    } else {
      // Remove foto adicional
      int fotoIndex = _mainImage != null ? index - 1 : index;
      if (fotoIndex < maisFotosIds.length) {
        fotosParaRemover.add({
          "id": maisFotosIds[fotoIndex],
          "link": maisFotosLinks[fotoIndex]
        });
        maisFotosIds.removeAt(fotoIndex);
        maisFotosLinks.removeAt(fotoIndex);
      }
    }
  });
}

// 🔹 Para remover foto NOVA (que ainda não foi enviada)
void _removerFotoNova(int index) {
  setState(() {
    novasFotos.removeAt(index);
  });
}

  Future<void> _salvarDoacao() async {
  // 🔹 Limpa erros antes de validar
  setState(() {
    nomeErro = null;
    categoriaErro = null;
    imagemErro = null;
  });

  // 🔹 Validações
  final nome = nomeController.text.trim();
  if (nome.isEmpty) {
    setState(() => nomeErro = "O nome não pode estar vazio");
    return;
  }

  if (categoriaSelecionada == null) {
    setState(() => categoriaErro = "Selecione uma categoria");
    return;
  }

  if (_mainImage == null && novasFotos.isEmpty) {
    setState(() => imagemErro = "Adicione pelo menos uma imagem");
    return;
  }

  try {
    // 🔹 Cria requisição MULTIPART (não JSON)
    var request = http.MultipartRequest(
      'PUT', 
      Uri.parse('$baseUrl/doacoes/${widget.doacaoId}')
    );

    // 🔹 Adiciona campos de texto
    request.fields['nome'] = nome;
    request.fields['usuarioId'] = usuarioId.toString();
    request.fields['ongId'] = ongSelecionada["id"].toString();
    request.fields['enderecoOngId'] = enderecoOngSelecionado["id"].toString();
    request.fields['categoriaDoacaoId'] = categoriaSelecionada!["id"].toString();

    // 🔹 Adiciona IDs das fotos para remover
    for (var foto in fotosParaRemover) {
      request.fields['idsFotosRemover'] = foto["id"].toString();
    }

    // 🔹 Adiciona NOVAS FOTOS como arquivos
    for (var novaFoto in novasFotos) {
      if (novaFoto is XFile) {
        var multipartFile = await http.MultipartFile.fromPath(
          'novasFotos',
          novaFoto.path,
          filename: 'foto_${DateTime.now().millisecondsSinceEpoch}.jpg',
        );
        request.files.add(multipartFile);
      }
    }

    print("🔹 Enviando PUT para: $baseUrl/doacoes/${widget.doacaoId}");
    print("🔹 Campos: ${request.fields}");
    print("🔹 Fotos para remover: ${fotosParaRemover.map((f) => f["id"])}");
    print("🔹 Novas fotos: ${novasFotos.length}");

    // 🔹 Envia a requisição
    var response = await request.send();
    var responseBody = await response.stream.bytesToString();

    print("🔹 Status code: ${response.statusCode}");
    print("🔹 Resposta do backend: $responseBody");

    if (response.statusCode == 200) {
      // ✅ sucesso
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => CustomPopup(
          title: "Sucesso!",
          message: "Alterações salvas com sucesso!",
          type: PopupType.success,
          onConfirm: () {
            Navigator.of(context).pop();
            Navigator.pushNamedAndRemoveUntil(
              context,
              '/minhasdoacoes',
              (route) => false,
            );
          },
        ),
      );
    } else {
      // ❌ erro do backend
      showDialog(
        context: context,
        builder: (_) => CustomPopup(
          title: "Erro!",
          message: "Não foi possível salvar a doação. Código: ${response.statusCode}",
          type: PopupType.error,
          onConfirm: () => Navigator.of(context).pop(),
        ),
      );
    }
  } catch (e) {
    print("❌ Erro ao enviar PUT: $e");
    showDialog(
      context: context,
      builder: (_) => CustomPopup(
        title: "Erro!",
        message: "Não foi possível salvar a doação: $e",
        type: PopupType.error,
        onConfirm: () => Navigator.of(context).pop(),
      ),
    );
  }
}

  Future<String?> _uploadImagem(XFile file) async {
    try {
      final supabase = Supabase.instance.client;

      // Nome único para não sobrescrever arquivos no bucket
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.name}';

      // Lê os bytes do XFile
      final bytes = await file.readAsBytes();

      // Faz upload (aqui usamos bytes em vez de File)
      await supabase.storage.from('tcc-images').uploadBinary(fileName, bytes);

      // Retorna a URL pública
      final publicUrl = supabase.storage
          .from('tcc-images')
          .getPublicUrl(fileName);

      return publicUrl;
    } catch (e) {
      print("Erro ao enviar imagem: $e");
      return null;
    }
  }

  final ImagePicker _picker = ImagePicker();

  Future<void> _selecionarImagemPrincipal() async {
  XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);

  if (pickedFile != null) {
    setState(() {
      // Se já tinha uma imagem principal, marca para remoção
      if (_mainImageId != null) {
        fotosParaRemover.add({
          "id": _mainImageId!,
          "link": _mainImage
        });
      }
      
      // Adiciona a nova imagem como XFile (será enviada como novaFoto)
      novasFotos.add(pickedFile);
      _mainImage = pickedFile.path; // Preview local
      _mainImageId = null; // Não tem ID ainda (é nova)
    });
  }
}

  Future<void> _adicionarMaisFotos(StateSetter dialogSetState) async {
  final List<XFile> pickedFiles = await _picker.pickMultiImage();
  if (pickedFiles.isNotEmpty) {
    // Use setState normal, não dialogSetState, pois estamos alterando estado da tela
    setState(() {
      novasFotos.addAll(pickedFiles);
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
      final uploadedUrl = await _uploadImagem(pickedFile);
      if (uploadedUrl != null) {
        dialogSetState(() {
          maisFotosLinks[index] = uploadedUrl;
        });
      }
    }
  }

  Future<void> _trocarFotoNova(int index, StateSetter dialogSetState) async {
  final XFile? pickedFile = await _picker.pickImage(
    source: ImageSource.gallery,
  );
  if (pickedFile != null) {
    dialogSetState(() {
      novasFotos[index] = pickedFile;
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

              return Stack(
                children: [
                  // 🔹 Container branco principal
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 🔹 Título centralizado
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

                        // 🔹 Conteúdo do modal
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
                                    (_mainImage != null ? 1 : 0) +
                                    maisFotosLinks.length +
                                    1,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: screenWidth * 0.02,
                                      mainAxisSpacing: screenWidth * 0.02,
                                      childAspectRatio: 1,
                                    ),
                                itemBuilder: (context, index) {
                                  // Botão adicionar fotos no final
                                  if (index ==
                                      ((_mainImage != null ? 1 : 0) +
                                          maisFotosLinks.length)) {
                                    return GestureDetector(
                                      onTap:
                                          () => _adicionarMaisFotos(
                                            dialogSetState,
                                          ),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.grey[200],
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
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
                                  if (_mainImage != null && index == 0) {
                                    return Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: _buildImage(
                                            _mainImage!,
                                            double.infinity,
                                          ),
                                        ),
                                        // Botão "Principal"
                                        Positioned(
                                          bottom: screenWidth * 0.01,
                                          right: screenWidth * 0.01,
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: screenWidth * 0.025,
                                              vertical: screenWidth * 0.005,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.black.withOpacity(
                                                0.8,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(6),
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
                                        // Botão editar mainImage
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
                                                    _mainImage = nova.path;
                                                  });
                                                });
                                              }
                                            },
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.white.withOpacity(
                                                  0.8,
                                                ),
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
                                        // Botão deletar mainImage
                                        Positioned(
                                          bottom: screenWidth * 0.01,
                                          left: screenWidth * 0.01,
                                          child: GestureDetector(
                                            onTap: () {
                                              dialogSetState(() {
                                                setState(() {
                                                  _mainImage = null;
                                                  if (maisFotosLinks
                                                      .isNotEmpty) {
                                                    _mainImage = maisFotosLinks
                                                        .removeAt(0);
                                                  }
                                                });
                                              });
                                            },
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.white.withOpacity(
                                                  0.8,
                                                ),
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

                                  // Outras fotos adicionais
                                  final fotoIndex =
                                      _mainImage != null ? index - 1 : index;
                                  final foto = maisFotosLinks[fotoIndex];

                                  return Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: _buildImage(
                                          foto,
                                          double.infinity,
                                        ),
                                      ),
                                      // Botão editar
                                      Positioned(
                                        top: screenWidth * 0.01,
                                        right: screenWidth * 0.01,
                                        child: GestureDetector(
                                          onTap: () => _trocarFotoNaLista(dialogSetState, index),
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(
                                                0.8,
                                              ),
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
                                      // Botão deletar
                                      Positioned(
                                        bottom: screenWidth * 0.01,
                                        left: screenWidth * 0.01,
                                        child: GestureDetector(
                                          onTap: () {
  dialogSetState(() {
    setState(() {
      // Marca a foto existente para remoção
      fotosParaRemover.add({
        "id": maisFotosIds[fotoIndex],
        "link": maisFotosLinks[fotoIndex]
      });
      maisFotosLinks.removeAt(fotoIndex);
      maisFotosIds.removeAt(fotoIndex);
    });
  });
                                          },
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(
                                                0.8,
                                              ),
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
                                },
                              ),
                            ),

                        SizedBox(height: screenWidth * 0.03),
                      ],
                    ),
                  ),

                  // 🔹 Botão X flutuando no canto superior direito
                  Positioned(
                    top: screenWidth * 0.04,
                    right: screenWidth * 0.04,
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
      Navigator.pushNamed(context, '/meuperfil');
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
                                                  _mainImage!, // <- passa a String da imagem principal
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
                                          '${maisFotosLinks.length + 1} ${(maisFotosLinks.length + 1) == 1 ? 'foto' : 'fotos'}',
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

                            Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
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
                                  TextFormField(
                                    controller: nomeController,
                                    style: TextStyle(
                                      color: AppColors.cinzaEscuro2,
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
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Campo obrigatório';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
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
                                      // Chips rolando horizontalmente
                                      Expanded(
                                        child: SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: Row(
                                            children:
                                                categorias.map((categoria) {
                                                  return Container(
                                                    margin: EdgeInsets.only(
                                                      right: screenWidth * 0.02,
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
                                                              categorias.remove(
                                                                categoria,
                                                              );
                                                              categoriaSelecionada =
                                                                  null;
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
                                                  );
                                                }).toList(),
                                          ),
                                        ),
                                      ),

                                      // Dropdown fixo à direita
                                      DropdownButtonHideUnderline(
                                        child: DropdownButton<
                                          Map<String, dynamic>
                                        >(
                                          value: null,
                                          icon: Icon(
                                            Icons.arrow_drop_down,
                                            color: AppColors.cinzaClaro,
                                            size: screenWidth * 0.06,
                                          ),
                                          dropdownColor: Colors.white,
                                          onChanged: (value) {
                                            if (value != null) {
                                              if (categorias.isEmpty) {
                                                setState(() {
                                                  categorias.add(value['nome']);
                                                  categoriaSelecionada = value;
                                                });
                                              } else {
                                                showDialog(
                                                  context: context,
                                                  barrierDismissible: false,
                                                  builder:
                                                      (_) => CustomPopup(
                                                        title: "OPS!",
                                                        message:
                                                            "Só pode escolher uma categoria",
                                                        type: PopupType.error,
                                                        onConfirm:
                                                            () =>
                                                                Navigator.of(
                                                                  context,
                                                                ).pop(),
                                                        onCancel:
                                                            () =>
                                                                Navigator.of(
                                                                  context,
                                                                ).pop(),
                                                      ),
                                                );
                                              }
                                            }
                                          },
                                          items:
                                              todasCategorias
                                                  .where(
                                                    (cat) =>
                                                        !categorias.contains(
                                                          cat['nome'],
                                                        ),
                                                  )
                                                  .map((cat) {
                                                    return DropdownMenuItem<
                                                      Map<String, dynamic>
                                                    >(
                                                      value: cat,
                                                      child: Text(
                                                        cat['nome'] ??
                                                            'Sem nome',
                                                        style: TextStyle(
                                                          fontFamily: 'Poppins',
                                                          fontSize:
                                                              screenWidth *
                                                              0.035,
                                                          color:
                                                              AppColors
                                                                  .cinzaEscuro,
                                                        ),
                                                      ),
                                                    );
                                                  })
                                                  .toList(),
                                        ),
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
                          onPressed: () async {
                            if (validarCampos()) {
                              try {
                                await _salvarDoacao();
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder:
                                      (_) => CustomPopup(
                                        title: "Sucesso!",
                                        message:
                                            "Alterações salvas com sucesso!",
                                        type: PopupType.success,
                                        onConfirm: () {
                                          Navigator.of(context).pop();
                                          Navigator.pushNamedAndRemoveUntil(
                                            context,
                                            '/minhasdoacoes',
                                            (route) => false,
                                          );
                                        },
                                      ),
                                );
                              } catch (e) {
                                showDialog(
                                  context: context,
                                  builder:
                                      (_) => CustomPopup(
                                        title: "Erro!",
                                        message:
                                            "Não foi possível salvar a doação.",
                                        type: PopupType.error,
                                        onConfirm:
                                            () => Navigator.of(context).pop(),
                                      ),
                                );
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.vermelhoEscuro1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: Center(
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
