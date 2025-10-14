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
import 'dart:async';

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
  bool _isLoading = true;

  DateTime? dataSelecionada;
  String? statusSelecionado;
  String? dataDoacaoOriginal;
  String? statusOriginal;
  int? ongIdOriginal;
  String? ongNomeOriginal;
  String? usuarioNomeOriginal;
  String? usuarioEmailOriginal;
  int? _ongId;
  int? _enderecoOngId;
  bool _isSaving = false;
  List<Map<String, dynamic>> _todasAsFotos = [];

  bool _isLocalImage(String? imagePath) {
    if (imagePath == null) return false;
    return imagePath.startsWith('blob:') ||
        imagePath.startsWith('/') ||
        imagePath.contains('file://') ||
        !imagePath.startsWith('http');
  }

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

  int? usuarioId;
  late final dynamic ongSelecionada;
  late final dynamic enderecoOngSelecionado;

  @override
  void initState() {
    super.initState();

    usuarioId = widget.usuarioId;
    ongSelecionada = widget.ongSelecionada;
    enderecoOngSelecionado = widget.enderecoOngSelecionado;

    _init();

    if (dataDoacaoOriginal != null && dataDoacaoOriginal!.isNotEmpty) {
      dataSelecionada = DateTime.tryParse(dataDoacaoOriginal!);
    }

    statusSelecionado = statusOriginal;
  }

  void _mostrarErro(String mensagem) {
    showDialog(
      context: context,
      builder:
          (_) => CustomPopup(
            title: "Erro!",
            message: mensagem,
            type: PopupType.error,
            onConfirm: () => Navigator.of(context).pop(),
          ),
    );
  }

  void _mostrarPopupSucesso() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => CustomPopup(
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
  }

  Future<void> _init() async {
    try {
      setState(() {
        _isLoading = true; // ← INICIA LOADING
      });

      usuarioId ??= await AuthService.getUserId();
      print('usuarioId após AuthService: $usuarioId');

      await _loadCategorias();
      await loadDoacao();
    } catch (e) {
      print("Erro na inicialização: $e");
      _mostrarErro("Erro ao carregar dados da doação");
    } finally {
      setState(() {
        _isLoading = false; // ← FINALIZA LOADING
      });
    }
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

  void _debugVariaveis() {
    print("=== DEBUG VARIÁVEIS ===");
    print("_ongId: $_ongId");
    print("ongIdOriginal: $ongIdOriginal");
    print("_enderecoOngId: $_enderecoOngId");
    print("widget.ongSelecionada: ${widget.ongSelecionada}");
    print("widget.enderecoOngSelecionado: ${widget.enderecoOngSelecionado}");
    print("========================");
  }

  Future<void> _carregarEnderecoOng(int ongId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/ongs/$ongId/enderecos'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> enderecos = jsonDecode(response.body);

        if (enderecos.isNotEmpty) {
          final enderecoPrincipal = enderecos.firstWhere(
            (endereco) => endereco['principal'] == true,
            orElse: () => enderecos[0],
          );

          setState(() {
            _enderecoOngId = enderecoPrincipal['id'] as int?;
          });

          print("🎯 Endereço da ONG carregado: $_enderecoOngId");
        } else {
          print("⚠️ ONG não tem endereços cadastrados");
          _usarFallbackParaEndereco();
        }
      } else {
        print("❌ Erro ao carregar endereços: ${response.statusCode}");
        _usarFallbackParaEndereco();
      }
    } catch (e) {
      print("❌ Erro ao carregar endereço da ONG: $e");
      _usarFallbackParaEndereco();
    }
  }

  void _usarFallbackParaEndereco() {
    setState(() {
      if (widget.enderecoOngSelecionado != null &&
          widget.enderecoOngSelecionado["id"] != null) {
        _enderecoOngId = widget.enderecoOngSelecionado["id"] as int?;
        print("🔄 Usando endereço do widget como fallback: $_enderecoOngId");
      } else {
        _enderecoOngId = 1;
        print("🔄 Usando endereço padrão: $_enderecoOngId");
      }
    });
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
      print('====================');

      final ongIdDaDoacao = doacao["ongId"] as int?;

      setState(() {
        nomeController.text = doacao["nome"] ?? "";

        dataDoacaoOriginal = doacao["dataDoacao"];
        statusOriginal = doacao["status"];
        if (dataDoacaoOriginal != null && dataDoacaoOriginal!.isNotEmpty) {
          dataSelecionada = DateTime.tryParse(dataDoacaoOriginal!);
        }
        statusSelecionado = statusOriginal;

        _ongId = ongIdDaDoacao;
        ongIdOriginal = ongIdDaDoacao;

        print("🎯 IDs capturados - ONG: $_ongId");

        final nomeCategoria = doacao["categoriaDoacao"] as String?;
        categoriaSelecionada = todasCategorias.firstWhereOrNull(
          (cat) => cat["nome"] == nomeCategoria,
        );
        categorias = nomeCategoria != null ? [nomeCategoria] : [];

        final arquivos = doacao["arquivosDoacao"] as List<dynamic>?;

        if (arquivos != null && arquivos.isNotEmpty) {
          // 🔹 PRIMEIRA FOTO SEMPRE É PRINCIPAL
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

      if (ongIdDaDoacao != null) {
        await _carregarEnderecoOng(ongIdDaDoacao);
      } else {
        print("❌ ongId não encontrado na doação");
      }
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

        final dataList = (responseData['items'] as List?) ?? [];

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

  // ========== MÉTODOS DE FOTOS CORRIGIDOS ==========

  // MÉTODO PARA ADICIONAR FOTOS (ATUALIZADO)
  void _adicionarFotosExtras(StateSetter dialogSetState) async {
    final ImagePicker picker = ImagePicker();
    final List<XFile>? selectedImages = await picker.pickMultiImage();

    if (selectedImages != null && selectedImages.isNotEmpty) {
      // ATUALIZA AMBOS OS ESTADOS
      setState(() {
        novasFotos.addAll(selectedImages);
      });
      dialogSetState(() {});

      print(
        "✅ ${selectedImages.length} fotos adicionadas. Total: ${novasFotos.length}",
      );
      print("📊 Total geral: ${_calcularTotalFotos()} fotos");
    }
  }

  void _atualizarModal(BuildContext context) {
    Navigator.of(context).pop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mostrarMaisFotosEditar(context);
    });
  }

  void _removerFotoPrincipal() {
    setState(() {
      if (_mainImageId != null) {
        fotosParaRemover.add({"id": _mainImageId!, "link": _mainImage});
      }

      // 🔹 MANTÉM A LÓGICA: quando remove a primeira, a segunda vira a primeira
      if (maisFotosLinks.isNotEmpty) {
        _mainImage = maisFotosLinks.first;
        _mainImageId = maisFotosIds.first;
        maisFotosLinks.removeAt(0);
        maisFotosIds.removeAt(0);
      } else if (novasFotos.isNotEmpty) {
        _mainImage = (novasFotos.first as XFile).path;
        _mainImageId = null;
        novasFotos.removeAt(0);
      } else {
        _mainImage = null;
        _mainImageId = null;
      }
      _debugFotos();
    });
  }

  void _removerFotoExtra(int index) {
    setState(() {
      if (_todasAsFotos[index]["id"] != null) {
        fotosParaRemover.add({
          "id": _todasAsFotos[index]["id"],
          "link": _todasAsFotos[index]["link"],
        });
      }
      _todasAsFotos.removeAt(index);
      _debugFotos();
    });
  }

  Future<void> _trocarFotoNova(int index, StateSetter dialogSetState) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      // ATUALIZA AMBOS OS ESTADOS
      setState(() {
        novasFotos[index] = pickedFile;
      });
      dialogSetState(() {});
    }
  }

  Future<void> _trocarFotoExtra(int index) async {
    final XFile? nova = await _picker.pickImage(source: ImageSource.gallery);

    if (nova != null) {
      setState(() {
        // Marca a foto antiga para remoção (se tiver ID)
        if (_todasAsFotos[index]["id"] != null) {
          fotosParaRemover.add({
            "id": _todasAsFotos[index]["id"],
            "link": _todasAsFotos[index]["link"],
          });
        }

        // Substitui a foto
        _todasAsFotos[index] = {
          "id": null, // Nova foto não tem ID
          "link": nova.path,
          "file": nova,
          "isLocal": true,
        };

        print("✅ Foto extra trocada no índice: $index");
        _debugFotos();
      });
    }
  }

  Future<void> _trocarFotoExistente(
    int index,
    StateSetter dialogSetState,
  ) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      // ATUALIZA AMBOS OS ESTADOS
      setState(() {
        fotosParaRemover.add({
          "id": maisFotosIds[index],
          "link": maisFotosLinks[index],
        });
        novasFotos.add(pickedFile);
        maisFotosLinks.removeAt(index);
        maisFotosIds.removeAt(index);
      });
      dialogSetState(() {});
    }
  }

  // 🔹 MÉTODO PARA TROCAR FOTO PRINCIPAL - VERSÃO DEFINITIVA
  Future<void> _trocarImagemPrincipal() async {
    final XFile? nova = await _picker.pickImage(source: ImageSource.gallery);
    if (nova != null) {
      setState(() {
        if (_mainImageId != null) {
          fotosParaRemover.add({"id": _mainImageId!, "link": _mainImage});
        }
        _mainImage = nova.path;
        _mainImageId = null;
        _debugFotos();
      });

      if (context.mounted) {
        Navigator.of(context).pop();
        Future.delayed(const Duration(milliseconds: 300), () {
          _mostrarMaisFotosEditar(context);
        });
      }
    }
  }

  // ========== MÉTODO SALVAR DOAÇÃO CORRIGIDO ==========

  Future<void> _salvarDoacao() async {
    _debugFotos();

    setState(() {
      nomeErro = null;
      categoriaErro = null;
      imagemErro = null;
    });

    final nome = nomeController.text.trim();
    if (nome.isEmpty) {
      setState(() => nomeErro = "O nome não pode estar vazio");
      return;
    }

    if (categoriaSelecionada == null) {
      setState(() => categoriaErro = "Selecione uma categoria");
      return;
    }

    setState(() => _isSaving = true);

    try {
      var request = http.MultipartRequest(
        'PUT',
        Uri.parse('$baseUrl/doacoes/${widget.doacaoId}'),
      );

      final ongId = ongIdOriginal ?? 1;
      final enderecoOngId = _enderecoOngId ?? 1;

      print("🎯 Dados para envio:");
      print("Nome: $nome");
      print("usuárioId: $usuarioId");
      print("ongId: $ongId");
      print("enderecoOngId: $enderecoOngId");
      print("categoriaDoacaoId: ${categoriaSelecionada!["id"]}");

      // 🔹 Campos OBRIGATÓRIOS
      request.fields['nome'] = nome;
      request.fields['usuarioId'] = usuarioId.toString();
      request.fields['ongId'] = ongId.toString();
      request.fields['enderecoOngId'] = enderecoOngId.toString();
      request.fields['categoriaDoacaoId'] =
          categoriaSelecionada!["id"].toString();

      // 🔹 **CAPTURAR ESTADO ATUAL DA INTERFACE**
      print("📸 CAPTURANDO ESTADO ATUAL DA INTERFACE");

      // 1. Fotos para remover (já existente)
      List<String> idsParaRemover = [];
      for (var foto in fotosParaRemover) {
        if (foto["id"] != null) {
          idsParaRemover.add(foto["id"].toString());
        }
      }

      if (idsParaRemover.isNotEmpty) {
        request.fields['idsFotosRemover'] = idsParaRemover.join(',');
        print("🗑️ IDs para remover: ${idsParaRemover.join(',')}");
      }

      // 🔹 **ENVIO BASEADO NO QUE ESTÁ NA INTERFACE**
      print("📸 ENVIO BASEADO NA INTERFACE VISÍVEL");

      // 🔥 FOTO PRINCIPAL - se for nova (não tem ID) ou foi substituída
      if (_mainImage != null && _mainImageId == null) {
        print("🎯 ENVIANDO NOVA FOTO PRINCIPAL DA INTERFACE");

        try {
          // Verifica se é um arquivo local (novo) ou URL (existente)
          if (_mainImage!.startsWith('/') || _mainImage!.contains('file://')) {
            final xFilePrincipal = XFile(_mainImage!);
            final bytes = await xFilePrincipal.readAsBytes();

            var multipartFile = http.MultipartFile.fromBytes(
              'novasFotos',
              bytes,
              filename:
                  'principal_${DateTime.now().millisecondsSinceEpoch}.jpg',
            );
            request.files.add(multipartFile);
            print("✅ FOTO PRINCIPAL NOVA enviada: ${xFilePrincipal.name}");
          } else {
            print(
              "⏭️ Foto principal é URL existente, não precisa enviar novamente",
            );
          }
        } catch (e) {
          print("❌ Erro ao processar foto principal: $e");
        }
      }

      // 🔥 FOTOS EXTRAS NOVAS - apenas as que são arquivos locais
      print("📸 Processando ${novasFotos.length} fotos novas da interface");
      int novasEnviadas = 0;

      for (var novaFoto in novasFotos) {
        // Verificar se é um XFile (nova foto) e não duplicada com a principal
        if (novaFoto is XFile) {
          if (_mainImage != null && novaFoto.path == _mainImage) {
            print("⏭️ Pulando foto que já é principal: ${novaFoto.name}");
            continue;
          }

          try {
            final bytes = await novaFoto.readAsBytes();
            var multipartFile = http.MultipartFile.fromBytes(
              'novasFotos',
              bytes,
              filename:
                  'extra_${DateTime.now().millisecondsSinceEpoch}_${novasEnviadas}.jpg',
            );
            request.files.add(multipartFile);
            novasEnviadas++;
            print("✅ Foto EXTRA enviada: ${novaFoto.name}");
          } catch (e) {
            print("❌ Erro na foto extra ${novaFoto.name}: $e");
          }
        }
      }

      print("📤 Total de novas fotos enviadas: ${request.files.length}");

      // 🔹 HEADERS
      request.headers['Accept'] = 'application/json';

      print("🚀 Enviando PUT para: $baseUrl/doacoes/${widget.doacaoId}");
      print("📦 Total de arquivos: ${request.files.length}");

      // 🔹 ENVIO
      try {
        var response = await request.send();
        var responseBody = await response.stream.bytesToString();

        print("📨 Status code: ${response.statusCode}");
        print("📨 Resposta do backend: $responseBody");

        setState(() => _isSaving = false);

        if (response.statusCode == 200) {
          _mostrarPopupSucesso();
        } else if (response.statusCode == 413) {
          _mostrarErro(
            "As imagens são muito grandes. Tente usar imagens menores.",
          );
        } else {
          _mostrarErro("Erro ${response.statusCode}: $responseBody");
        }
      } catch (e) {
        setState(() => _isSaving = false);
        print("❌ Erro ao enviar PUT: $e");

        if (e.toString().contains('XMLHttpRequest')) {
          _mostrarErro(
            "Erro de conexão. Verifique sua internet e tente novamente.",
          );
        } else if (e.toString().contains('Timeout')) {
          _mostrarErro("A requisição demorou muito. Tente novamente.");
        } else {
          _mostrarErro("Erro de conexão: $e");
        }
      }
    } catch (e) {
      setState(() => _isSaving = false);
      print("❌ Erro ao preparar requisição: $e");
      _mostrarErro("Erro ao preparar os dados: $e");
    }
  }

  // ========== MÉTODOS AUXILIARES ==========

  Future<void> _selecionarImagemPrincipal() async {
    XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        if (_mainImageId != null) {
          fotosParaRemover.add({"id": _mainImageId!, "link": _mainImage});
          print(
            "🗑️ Marcando foto principal anterior para remoção: $_mainImageId",
          );
        }

        // 🔹 DEFINE DIRETAMENTE COMO PRINCIPAL SEM ADICIONAR ÀS EXTRAS
        _mainImage = pickedFile.path;
        _mainImageId = null;

        // 🔹 REMOVE DA LISTA DE EXTRAS SE EXISTIR
        novasFotos.removeWhere((foto) {
          if (foto is XFile) {
            return foto.path == pickedFile.path;
          }
          return false;
        });

        print("✅ Nova foto PRINCIPAL definida: ${pickedFile.name}");
        _debugFotos();
      });
    }
  }

  void _debugOrdemFotos(List<XFile> fotosParaEnviar) {
    print("=== 🔄 DEBUG ORDEM DE ENVIO ===");
    for (int i = 0; i < fotosParaEnviar.length; i++) {
      print("   $i. ${fotosParaEnviar[i].name} ${i == 0 ? '← PRINCIPAL' : ''}");
    }
    print("================================");
  }

  void _debugFotos() {
    print("=== 🎯 DEBUG FOTOS - ESTADO ATUAL ===");
    print("📸 PRINCIPAL: ${_mainImage != null ? 'Sim' : 'Não'}");
    if (_mainImage != null) {
      print("   - ID: $_mainImageId");
      print("   - Tipo: ${_mainImageId == null ? 'NOVA' : 'EXISTENTE'}");
    }

    print("📸 EXISTENTES: ${maisFotosLinks.length}");
    for (int i = 0; i < maisFotosLinks.length; i++) {
      print("   $i. ID: ${maisFotosIds[i]}");
    }

    print("📸 NOVAS: ${novasFotos.length}");
    for (int i = 0; i < novasFotos.length; i++) {
      if (novasFotos[i] is XFile) {
        print("   $i. ${(novasFotos[i] as XFile).name}");
      }
    }

    print("📊 TOTAL NA INTERFACE: ${_calcularTotalFotos()} fotos");
    print("=====================================");
  }

  // ========== MODAL DE FOTOS ==========

  void _atualizarFotosNoModal() {
    // Este método será chamado quando sair do modal para atualizar o estado principal
    setState(() {
      // O estado já está atualizado porque trabalhamos diretamente com as listas
      // principais (_mainImage, maisFotosLinks, novasFotos)
      print("🔄 Estado das fotos atualizado após modal");
      _debugFotos();
    });
  }

  int _calcularTotalFotos() {
    int total = 0;
    if (_mainImage != null) total++;
    total += maisFotosLinks.length;
    total += novasFotos.length;
    return total;
  }

  String _getTextoFotos() {
    final total = _calcularTotalFotos();
    return '$total ${total == 1 ? 'foto' : 'fotos'}';
  }

  void _mostrarMaisFotosEditar(BuildContext context) {
    _debugFotos();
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
              // CALCULA O TOTAL DE FOTOS VISÍVEIS NA INTERFACE
              final int totalFotosVisiveis =
                  (_mainImage != null ? 1 : 0) +
                  maisFotosLinks.length +
                  novasFotos.length;

              return Stack(
                children: [
                  Container(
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

                        totalFotosVisiveis == 0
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
                                      () =>
                                          _adicionarFotosExtras(dialogSetState),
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
                                    totalFotosVisiveis +
                                    1, // +1 para o botão adicionar
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: screenWidth * 0.02,
                                      mainAxisSpacing: screenWidth * 0.02,
                                      childAspectRatio: 1,
                                    ),
                                itemBuilder: (context, index) {
                                  // BOTÃO ADICIONAR FOTOS NO FINAL
                                  if (index == totalFotosVisiveis) {
                                    return GestureDetector(
                                      onTap:
                                          () => _adicionarFotosExtras(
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

                                  // PRIMEIRA FOTO (sem label de "Principal")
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
                                        // Botão editar
                                        Positioned(
                                          top: screenWidth * 0.01,
                                          right: screenWidth * 0.01,
                                          child: GestureDetector(
                                            onTap: _trocarImagemPrincipal,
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
                                                color: Color.fromARGB(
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
                                                _removerFotoPrincipal();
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
                                                color: Color.fromARGB(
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

                                  // AJUSTA O ÍNDICE
                                  final adjustedIndex =
                                      _mainImage != null ? index - 1 : index;

                                  // FOTOS EXISTENTES
                                  if (adjustedIndex < maisFotosLinks.length) {
                                    final fotoIndex = adjustedIndex;
                                    final foto = maisFotosLinks[fotoIndex];

                                    return Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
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
                                            onTap:
                                                () => _trocarFotoExistente(
                                                  fotoIndex,
                                                  dialogSetState,
                                                ),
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
                                                color: Color.fromARGB(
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
                                                  fotosParaRemover.add({
                                                    "id":
                                                        maisFotosIds[fotoIndex],
                                                    "link":
                                                        maisFotosLinks[fotoIndex],
                                                  });
                                                  maisFotosLinks.removeAt(
                                                    fotoIndex,
                                                  );
                                                  maisFotosIds.removeAt(
                                                    fotoIndex,
                                                  );
                                                });
                                                dialogSetState(() {});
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
                                                color: Color.fromARGB(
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

                                  // NOVAS FOTOS
                                  final novaFotoIndex =
                                      adjustedIndex - maisFotosLinks.length;
                                  if (novaFotoIndex < novasFotos.length) {
                                    final foto = novasFotos[novaFotoIndex];

                                    return Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: _buildImage(
                                            foto,
                                            double.infinity,
                                          ),
                                        ),
                                        // Indicador "NOVA"
                                        Positioned(
                                          top: screenWidth * 0.01,
                                          left: screenWidth * 0.01,
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                              horizontal: screenWidth * 0.02,
                                              vertical: screenWidth * 0.005,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.green,
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              'NOVA',
                                              style: TextStyle(
                                                fontFamily: 'Poppins',
                                                fontSize: screenWidth * 0.025,
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                        // Botão editar
                                        Positioned(
                                          top: screenWidth * 0.01,
                                          right: screenWidth * 0.01,
                                          child: GestureDetector(
                                            onTap:
                                                () => _trocarFotoNova(
                                                  novaFotoIndex,
                                                  dialogSetState,
                                                ),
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
                                                color: Color.fromARGB(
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
                                              // ATUALIZA AMBOS OS ESTADOS
                                              setState(() {
                                                novasFotos.removeAt(
                                                  novaFotoIndex,
                                                );
                                              });
                                              dialogSetState(() {});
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
                                                color: Color.fromARGB(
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

                                  return Container();
                                },
                              ),
                            ),

                        SizedBox(height: screenWidth * 0.03),

                        // BOTÃO PARA SALVAR AS ALTERAÇÕES - MAIS FINO
                        SizedBox(
                          width: buttonWidth - 30,
                          height: 45, // 🔽 ALTURA REDUZIDA (era 50)
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.verdeEscuro1,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              padding:
                                  EdgeInsets.zero, // 🔽 REMOVE PADDING INTERNO
                            ),
                            onPressed: () {
                              // Atualiza o estado principal antes de fechar o modal
                              _atualizarFotosNoModal();
                              Navigator.of(context).pop();

                              // Força uma reconstrução da interface se necessário
                              if (context.mounted) {
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  setState(() {});
                                });
                              }
                            },
                            child: Text(
                              'Salvar',
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: screenWidth * 0.04,
                                color: Colors.white,
                                fontWeight:
                                    FontWeight.w600, // 🔽 TEXTO MAIS NEGRITO
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 🔽 BOTÃO X PARA FECHAR - ADICIONADO AQUI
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

  // MÉTODO PARA CAPTURAR TODAS AS FOTOS VISÍVEIS
  void _capturarFotosParaEnvio() {
    // 1. FOTOS EXISTENTES QUE PERMANECERAM
    final fotosExistentesRestantes = maisFotosLinks;

    // 2. NOVAS FOTOS ADICIONADAS (arquivos)
    final fotosNovas = novasFotos;

    // 3. FOTOS PARA REMOVER
    final fotosRemovidas = fotosParaRemover;

    print('=== FOTOS CAPTURADAS DA INTERFACE ===');
    print('Fotos existentes restantes: ${fotosExistentesRestantes.length}');
    print('Novas fotos: ${fotosNovas.length}');
    print('Fotos para remover: ${fotosRemovidas.length}');
    print(
      'Total de fotos visíveis: ${(_mainImage != null ? 1 : 0) + fotosExistentesRestantes.length + fotosNovas.length}',
    );

    // AQUI VOCÊ PODE ENVIAR ESSES DADOS PARA O BACKEND
    // ou processar como necessário
  }

  // Widget auxiliar para construir itens de foto extra
  Widget _buildFotoExtraItem({
    required dynamic image,
    required bool isNew,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isNew ? Colors.green : Colors.grey[300]!,
              width: isNew ? 2 : 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: _buildImage(image, double.infinity),
          ),
        ),

        // Badge "NOVA"
        if (isNew)
          Positioned(
            top: 4,
            left: 4,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'NOVA',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

        // Botões de ação
        Positioned(
          bottom: 4,
          right: 4,
          child: Row(
            children: [
              GestureDetector(
                onTap: onEdit,
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(Icons.edit, size: 12, color: Colors.white),
                ),
              ),
              SizedBox(width: 4),
              GestureDetector(
                onTap: onDelete,
                child: Container(
                  padding: EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Icon(Icons.delete, size: 12, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ========== MÉTODOS DE UI ==========

  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.cinzaClaro),
              strokeWidth: 4,
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(dynamic foto, double size) {
    if (foto == null)
      return Container(color: Colors.grey, width: size, height: size);

    if (foto is String) {
      return Image.network(foto, width: size, height: size, fit: BoxFit.cover);
    } else if (foto is XFile) {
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
    }

    return Container(color: Colors.grey, width: size, height: size);
  }

  Widget _buildFotoItem({
    required BuildContext context,
    required Map<String, dynamic> foto,
    required int index,
    required bool isPrincipal,
    required VoidCallback onTrocar,
    required VoidCallback onRemover,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          // THUMBNAIL
          Container(
            width: 60,
            height: 60,
            child: _buildImage(foto["file"] ?? foto["link"], 60),
          ),

          SizedBox(width: 10),

          // INFORMAÇÕES
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPrincipal ? 'Foto Principal' : 'Foto Extra ${index}',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  foto["id"] != null ? 'Existente (ID: ${foto["id"]})' : 'Nova',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),

          // BOTÕES DE AÇÃO
          Row(
            children: [
              IconButton(
                onPressed: onTrocar,
                icon: Icon(Icons.edit, color: Colors.blue),
              ),
              IconButton(
                onPressed: onRemover,
                icon: Icon(Icons.delete, color: Colors.red),
              ),
            ],
          ),
        ],
      ),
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

  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingScreen(); // ← MOSTRA LOADING
    }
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
                                          _getTextoFotos(), // Usa o método auxiliar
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
                      // Botão ALTERAR
                      SizedBox(height: 32),
                      SizedBox(
                        width: buttonWidth,
                        height: 48,
                        child: ElevatedButton(
                          onPressed:
                              _isSaving
                                  ? null
                                  : () async {
                                    if (validarCampos()) {
                                      await _salvarDoacao();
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
                            child:
                                _isSaving
                                    ? SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    )
                                    : Text(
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
