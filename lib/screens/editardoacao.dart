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
    usuarioId ??= await AuthService.getUserId();
    print('usuarioId após AuthService: $usuarioId');

    await _loadCategorias();
    await loadDoacao();
    setState(() {});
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

  Future<void> _adicionarFotosExtras() async {
    final List<XFile> pickedFiles = await _picker.pickMultiImage();
    if (pickedFiles.isNotEmpty) {
      setState(() {
        // 🔹 **CORREÇÃO: ADICIONA APENAS COMO EXTRAS, NUNCA SUBSTITUI A PRINCIPAL**
        novasFotos.addAll(pickedFiles);
        print(
          "✅ Adicionadas ${pickedFiles.length} fotos EXTRAS (não principais)",
        );
        _debugFotos();
      });

      _atualizarModal(context);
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
      print("🔹 Iniciando remoção da foto principal...");

      // 🔹 MARCA A FOTO PRINCIPAL ATUAL PARA REMOÇÃO
      if (_mainImageId != null) {
        fotosParaRemover.add({"id": _mainImageId!, "link": _mainImage});
        print("🗑️ Marcando foto principal para remoção: $_mainImageId");
      }

      // 🔹 **LÓGICA: SEGUNDA FOTO VIRA PRIMEIRA (PRINCIPAL) AUTOMATICAMENTE**
      bool promovida = false;

      // 1. Tenta promover das fotos existentes (maisFotosLinks)
      if (maisFotosLinks.isNotEmpty) {
        _mainImage = maisFotosLinks.first;
        _mainImageId = maisFotosIds.first;
        maisFotosLinks.removeAt(0);
        maisFotosIds.removeAt(0);
        promovida = true;
        print(
          "👑 Promovida primeira foto existente como principal: $_mainImageId",
        );
      }
      // 2. Tenta promover das novas fotos extras
      else if (novasFotos.isNotEmpty) {
        _mainImage = (novasFotos.first as XFile).path;
        _mainImageId = null;
        novasFotos.removeAt(0);
        promovida = true;
        print("👑 Promovida primeira nova foto como principal");
      }
      // 3. Não há mais fotos
      else {
        _mainImage = null;
        _mainImageId = null;
        print("📭 Nenhuma foto restante após remoção da principal");
      }

      _debugFotos();
    });
  }

  void _removerFotoExtra(int index) {
    setState(() {
      // A primeira (0) é a principal, então extras começam do índice 1
      if (index > 0 && index < _todasAsFotos.length) {
        // Marca para remoção se tiver ID
        if (_todasAsFotos[index]["id"] != null) {
          fotosParaRemover.add({
            "id": _todasAsFotos[index]["id"],
            "link": _todasAsFotos[index]["link"],
          });
        }

        _todasAsFotos.removeAt(index);
        print("🗑️ Foto extra removida do índice: $index");
        _debugFotos();
      }
    });
  }

  Future<void> _trocarFotoNova(int index, StateSetter dialogSetState) async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      dialogSetState(() {
        setState(() {
          novasFotos[index] = pickedFile;
        });
      });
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
      dialogSetState(() {
        setState(() {
          // Marca a foto existente para remoção
          fotosParaRemover.add({
            "id": maisFotosIds[index],
            "link": maisFotosLinks[index],
          });
          // Adiciona a nova foto como EXTRA (não principal)
          novasFotos.add(pickedFile);
          // Remove a foto antiga
          maisFotosLinks.removeAt(index);
          maisFotosIds.removeAt(index);
        });
      });
    }
  }

  // 🔹 MÉTODO PARA TROCAR FOTO PRINCIPAL - VERSÃO DEFINITIVA
  Future<void> _trocarImagemPrincipal() async {
    final XFile? nova = await _picker.pickImage(source: ImageSource.gallery);
    if (nova != null) {
      // Fecha o modal primeiro
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      // Atualiza o estado
      setState(() {
        // 🔹 MARCA A FOTO PRINCIPAL ATUAL PARA REMOÇÃO (se tiver ID)
        if (_mainImageId != null) {
          fotosParaRemover.add({"id": _mainImageId!, "link": _mainImage});
          print(
            "🗑️ Marcando foto principal atual para remoção: $_mainImageId",
          );
        }

        // 🔹 **CORREÇÃO CRÍTICA: SUBSTITUI DIRETAMENTE A PRIMEIRA FOTO**
        // A nova foto se torna a PRIMEIRA (principal) imediatamente
        _mainImage = nova.path;
        _mainImageId = null; // É nova, não tem ID ainda

        print("✅ NOVA FOTO PRINCIPAL definida: ${nova.name}");
        _debugFotos();
      });

      // Reabre o modal
      if (context.mounted) {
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

      // 🔹 Fotos para remover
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

      // 🔹 **LÓGICA DE ENVIO CORRIGIDA - PRIMEIRA SEMPRE É PRINCIPAL**
      print("📸 ENVIO DE FOTOS - PRIMEIRA SEMPRE PRINCIPAL");

      // 1. 🔥 PRIMEIRO: Envia a NOVA IMAGEM PRINCIPAL (se foi trocada)
      if (_mainImage != null && _mainImageId == null) {
        print("🎯 ENVIANDO NOVA FOTO PRINCIPAL...");

        try {
          final xFilePrincipal = XFile(_mainImage!);
          final bytes = await xFilePrincipal.readAsBytes();

          var multipartFile = http.MultipartFile.fromBytes(
            'novasFotos',
            bytes,
            filename: 'principal_${DateTime.now().millisecondsSinceEpoch}.jpg',
          );
          request.files.add(multipartFile);
          print(
            "✅ FOTO PRINCIPAL enviada como PRIMEIRA: ${xFilePrincipal.name}",
          );
        } catch (e) {
          print("❌ Erro ao enviar nova foto principal: $e");
        }
      }

      // 2. FOTOS EXTRAS EXISTENTES (já estão no backend, não precisam ser reenviadas)
      // Apenas mantemos a ordem: principal primeiro, depois extras

      // 3. FOTOS EXTRAS NOVAS
      for (var novaFoto in novasFotos.whereType<XFile>()) {
        try {
          final bytes = await novaFoto.readAsBytes();
          var multipartFile = http.MultipartFile.fromBytes(
            'novasFotos',
            bytes,
            filename:
                'extra_${DateTime.now().millisecondsSinceEpoch}_${novaFoto.name}.jpg',
          );
          request.files.add(multipartFile);
          print("✅ Foto EXTRA enviada: ${novaFoto.name}");
        } catch (e) {
          print("❌ Erro na foto extra ${novaFoto.name}: $e");
        }
      }

      // 🔹 HEADERS
      request.headers['Accept'] = 'application/json';

      print("🚀 Enviando PUT para: $baseUrl/doacoes/${widget.doacaoId}");
      print("📦 Total de arquivos: ${request.files.length}");

      // 🔹 ENVIO COM TRATAMENTO DE ERRO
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
        // 🔹 SE JÁ EXISTIA UMA IMAGEM PRINCIPAL, MARCA PARA REMOÇÃO
        if (_mainImageId != null) {
          fotosParaRemover.add({"id": _mainImageId!, "link": _mainImage});
          print(
            "🗑️ Marcando foto principal anterior para remoção: $_mainImageId",
          );
        }

        // 🔹 **DEFINE DIRETAMENTE COMO PRIMEIRA FOTO (PRINCIPAL)**
        // NÃO adiciona às fotos extras
        _mainImage = pickedFile.path;
        _mainImageId = null;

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
    print("=== 🎯 DEBUG FOTOS - PRIMEIRA É PRINCIPAL ===");
    print("📸 FOTO PRINCIPAL (PRIMEIRA):");
    print("   - _mainImage: ${_mainImage?.substring(0, 50)}...");
    print("   - _mainImageId: $_mainImageId");
    print("   - É local?: ${_isLocalImage(_mainImage)}");

    print("📸 FOTOS EXISTENTES EXTRAS: ${maisFotosLinks.length}");
    for (int i = 0; i < maisFotosLinks.length; i++) {
      print(
        "   - Extra existente $i: ${maisFotosLinks[i].substring(0, 50)}... (ID: ${maisFotosIds[i]})",
      );
    }

    print("📸 NOVAS FOTOS EXTRAS: ${novasFotos.length}");
    for (int i = 0; i < novasFotos.length; i++) {
      if (novasFotos[i] is XFile) {
        print("   - Nova extra $i: ${(novasFotos[i] as XFile).name}");
      } else {
        print("   - Nova extra $i: ${novasFotos[i]}");
      }
    }

    print("🗑️ FOTOS PARA REMOVER: ${fotosParaRemover.length}");
    for (int i = 0; i < fotosParaRemover.length; i++) {
      print("   - Remover $i: ID ${fotosParaRemover[i]["id"]}");
    }

    print("=============================================");
  }

  // ========== MODAL DE FOTOS ==========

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
              final int totalFotos =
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
                                  onPressed: () => _adicionarFotosExtras(),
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
                                    novasFotos.length +
                                    1,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: screenWidth * 0.02,
                                      mainAxisSpacing: screenWidth * 0.02,
                                      childAspectRatio: 1,
                                    ),
                                itemBuilder: (context, index) {
                                  final totalItensReais =
                                      (_mainImage != null ? 1 : 0) +
                                      maisFotosLinks.length +
                                      novasFotos.length;

                                  // 🔹 BOTÃO ADICIONAR FOTOS NO FINAL
                                  if (index == totalItensReais) {
                                    return GestureDetector(
                                      onTap: () => _adicionarFotosExtras(),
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

                                  // 🔹 SE TIVER MAINIMAGE, O ÍNDICE 0 É ELA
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

                                  // 🔹 AJUSTA O ÍNDICE PARA PULAR A MAINIMAGE SE EXISTIR
                                  final adjustedIndex =
                                      _mainImage != null ? index - 1 : index;

                                  // 🔹 FOTOS EXISTENTES (maisFotosLinks)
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

                                  // 🔹 NOVAS FOTOS (novasFotos)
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
                                                  novasFotos.removeAt(
                                                    novaFotoIndex,
                                                  );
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

                                  return Container();
                                },
                              ),
                            ),

                        SizedBox(height: screenWidth * 0.03),
                      ],
                    ),
                  ),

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

  // ========== MÉTODOS DE UI ==========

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

  // ... (adicione aqui o build method e outros métodos que você já tem)

  final ImagePicker _picker = ImagePicker();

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
