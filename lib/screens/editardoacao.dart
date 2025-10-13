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
        for (var novaFoto in pickedFiles) {
          // Evita duplicação com a foto principal
          if (_mainImage != null && novaFoto.path == _mainImage) {
            continue;
          }
          novasFotos.add(novaFoto);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '✅ ${pickedFiles.length} foto(s) extra(s) adicionada(s)',
          ),
          backgroundColor: Colors.blue,
          duration: Duration(seconds: 2),
        ),
      );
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
      print("🔹 REMOVENDO FOTO PRINCIPAL COMPLETAMENTE");

      // 🔹 MARCA A FOTO PRINCIPAL ATUAL PARA REMOÇÃO
      if (_mainImageId != null) {
        fotosParaRemover.add({"id": _mainImageId!, "link": _mainImage});
        print("🗑️ Marcando foto principal para remoção: $_mainImageId");
      }

      // 🔹 **PROMOVE A PRÓXIMA FOTO COMO PRINCIPAL**
      if (maisFotosLinks.isNotEmpty) {
        _mainImage = maisFotosLinks.first;
        _mainImageId = maisFotosIds.first;
        maisFotosLinks.removeAt(0);
        maisFotosIds.removeAt(0);
        print("👑 Primeira foto extra agora é a principal: $_mainImageId");
      } else if (novasFotos.isNotEmpty) {
        _mainImage = (novasFotos.first as XFile).path;
        _mainImageId = null;
        novasFotos.removeAt(0);
        print("👑 Primeira nova foto agora é a principal");
      } else {
        _mainImage = null;
        _mainImageId = null;
        print("📭 Nenhuma foto restante");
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

  Future<void> _trocarFotoNova(int index) async {
    final XFile? nova = await _picker.pickImage(source: ImageSource.gallery);
    if (nova != null) {
      setState(() {
        novasFotos[index] = nova;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Nova foto alterada'),
          backgroundColor: Colors.blue,
          duration: Duration(seconds: 2),
        ),
      );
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

  Future<void> _trocarFotoExistente(int index) async {
    final XFile? nova = await _picker.pickImage(source: ImageSource.gallery);
    if (nova != null) {
      setState(() {
        // Marca a foto antiga para remoção
        fotosParaRemover.add({
          "id": maisFotosIds[index],
          "link": maisFotosLinks[index],
        });
        // Adiciona a nova foto como extra
        novasFotos.add(nova);
        // Remove a foto antiga
        maisFotosLinks.removeAt(index);
        maisFotosIds.removeAt(index);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Foto extra alterada'),
          backgroundColor: Colors.blue,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // 🔹 MÉTODO PARA TROCAR FOTO PRINCIPAL - VERSÃO DEFINITIVA
  Future<void> _trocarImagemPrincipal() async {
    final XFile? nova = await _picker.pickImage(source: ImageSource.gallery);
    if (nova != null) {
      setState(() {
        // Marca a foto principal atual para remoção (se existir)
        if (_mainImageId != null) {
          fotosParaRemover.add({"id": _mainImageId!, "link": _mainImage});
        }

        // Define a nova foto como principal
        _mainImage = nova.path;
        _mainImageId = null;

        print("✅ Foto principal alterada: ${nova.name}");
      });

      // Feedback visual
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('Foto principal alterada com sucesso!'),
            ],
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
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

      // 🔹 **LÓGICA RADICAL: APENAS REMOVE E ENVIA O QUE PRECISA**
      List<String> idsParaRemover = [];

      // 1. Adiciona fotos marcadas para remoção manual
      for (var foto in fotosParaRemover) {
        if (foto["id"] != null) {
          idsParaRemover.add(foto["id"].toString());
        }
      }

      if (idsParaRemover.isNotEmpty) {
        request.fields['idsFotosRemover'] = idsParaRemover.join(',');
        print("🗑️ IDs para remover: ${idsParaRemover.join(',')}");
      }

      // 🔹 **ENVIO SIMPLIFICADO: APENAS FOTOS NOVAS**
      print("📸 ENVIO SIMPLIFICADO - APENAS FOTOS NOVAS");

      // 🔥 PRIMEIRO E MAIS IMPORTANTE: A NOVA FOTO PRINCIPAL
      if (_mainImage != null && _mainImageId == null) {
        print("🎯 ENVIANDO NOVA FOTO PRINCIPAL");

        try {
          final xFilePrincipal = XFile(_mainImage!);
          final bytes = await xFilePrincipal.readAsBytes();

          var multipartFile = http.MultipartFile.fromBytes(
            'novasFotos',
            bytes,
            filename: 'principal_${DateTime.now().millisecondsSinceEpoch}.jpg',
          );
          request.files.add(multipartFile);
          print("✅ FOTO PRINCIPAL enviada: ${xFilePrincipal.name}");
        } catch (e) {
          print("❌ Erro ao enviar nova foto principal: $e");
        }
      }

      // 🔥 FOTOS EXTRAS NOVAS (apenas as que não são a principal)
      for (var novaFoto in novasFotos.whereType<XFile>()) {
        // Verificação para evitar duplicação com a principal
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
        // 🔹 SE JÁ EXISTIA UMA IMAGEM PRINCIPAL, MARCA PARA REMOÇÃO
        if (_mainImageId != null) {
          fotosParaRemover.add({"id": _mainImageId!, "link": _mainImage});
        }

        // 🔹 DEFINE DIRETAMENTE COMO PRINCIPAL
        _mainImage = pickedFile.path;
        _mainImageId = null;

        print("✅ Nova foto PRINCIPAL selecionada: ${pickedFile.name}");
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
    print("=== 🎯 DEBUG FOTOS - SUBSTITUIÇÃO COMPLETA ===");
    print("📸 FOTO PRINCIPAL:");
    print("   - _mainImage: ${_mainImage?.substring(0, 50)}...");
    print("   - _mainImageId: $_mainImageId");
    print("   - Status: ${_mainImageId == null ? 'NOVA' : 'EXISTENTE'}");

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
      }
    }

    print("🗑️ FOTOS PARA REMOVER: ${fotosParaRemover.length}");
    for (int i = 0; i < fotosParaRemover.length; i++) {
      print("   - Remover $i: ID ${fotosParaRemover[i]["id"]}");
    }

    print("==============================================");
  }

  // ========== MODAL DE FOTOS ==========

  void _mostrarMaisFotosEditar(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        final screenWidth = MediaQuery.of(context).size.width;

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Cabeçalho
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Gerenciar Fotos',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.verdeEscuro1,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close, color: AppColors.cinzaEscuro),
                    ),
                  ],
                ),

                SizedBox(height: 20),

                // SEÇÃO DA FOTO PRINCIPAL
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green, width: 2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '📸 FOTO PRINCIPAL',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.green[800],
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 12),

                      if (_mainImage != null)
                        Row(
                          children: [
                            // Preview da foto principal
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.green,
                                  width: 2,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: _buildImage(_mainImage!, 80),
                              ),
                            ),

                            SizedBox(width: 16),

                            // Botões de ação
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Esta foto aparece como principal',
                                    style: TextStyle(
                                      color: AppColors.cinzaEscuro,
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Row(
                                    children: [
                                      ElevatedButton.icon(
                                        icon: Icon(Icons.edit, size: 16),
                                        label: Text('Trocar'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.blue,
                                          foregroundColor: Colors.white,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                        ),
                                        onPressed: _trocarImagemPrincipal,
                                      ),
                                      SizedBox(width: 8),
                                      ElevatedButton.icon(
                                        icon: Icon(Icons.delete, size: 16),
                                        label: Text('Remover'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                          foregroundColor: Colors.white,
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                        ),
                                        onPressed: _removerFotoPrincipal,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Nenhuma foto principal definida',
                              style: TextStyle(color: AppColors.cinzaClaro),
                            ),
                            SizedBox(height: 8),
                            ElevatedButton.icon(
                              icon: Icon(Icons.add_photo_alternate, size: 16),
                              label: Text('Definir Foto Principal'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: _trocarImagemPrincipal,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // SEÇÃO DAS FOTOS EXTRAS
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '🖼️ FOTOS EXTRAS',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[800],
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(width: 8),
                          Badge(
                            backgroundColor: Colors.blue,
                            label: Text(
                              '${maisFotosLinks.length + novasFotos.length}',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),

                      // Grid de fotos extras
                      // Grid de fotos extras
                      if (maisFotosLinks.isEmpty && novasFotos.isEmpty)
                        Column(
                          children: [
                            Text(
                              'Nenhuma foto extra adicionada',
                              style: TextStyle(color: AppColors.cinzaClaro),
                            ),
                            SizedBox(height: 12),
                          ],
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                                childAspectRatio: 1,
                              ),
                          itemCount: maisFotosLinks.length + novasFotos.length,
                          itemBuilder: (context, index) {
                            // Fotos existentes
                            if (index < maisFotosLinks.length) {
                              return _buildFotoExtraItem(
                                image: maisFotosLinks[index],
                                isNew: false,
                                onEdit:
                                    () => _trocarFotoExistente(
                                      index,
                                    ), // 🔹 CORRIGIDO
                                onDelete: () {
                                  setState(() {
                                    fotosParaRemover.add({
                                      "id": maisFotosIds[index],
                                      "link": maisFotosLinks[index],
                                    });
                                    maisFotosLinks.removeAt(index);
                                    maisFotosIds.removeAt(index);
                                  });
                                },
                              );
                            }

                            // Novas fotos
                            final novaIndex = index - maisFotosLinks.length;
                            return _buildFotoExtraItem(
                              image: novasFotos[novaIndex],
                              isNew: true,
                              onEdit:
                                  () => _trocarFotoNova(
                                    novaIndex,
                                  ), // 🔹 CORRIGIDO
                              onDelete: () {
                                setState(() {
                                  novasFotos.removeAt(novaIndex);
                                });
                              },
                            );
                          },
                        ),

                      // Botão adicionar fotos extras
                      SizedBox(height: 12),
                      OutlinedButton.icon(
                        icon: Icon(Icons.add, size: 16),
                        label: Text('Adicionar Mais Fotos'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.blue,
                          side: BorderSide(color: Colors.blue),
                        ),
                        onPressed: _adicionarFotosExtras,
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // BOTÕES DE AÇÃO
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text('Fechar'),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.verdeEscuro1,
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          _salvarDoacao();
                        },
                        child: Text('Salvar Alterações'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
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
    // SEÇÃO DE FOTOS
    Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.photo_library, color: AppColors.verdeEscuro1),
              SizedBox(width: 8),
              Text(
                'Fotos da Doação',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.verdeEscuro1,
                ),
              ),
            ],
          ),

          SizedBox(height: 16),

          // Foto principal preview
          if (_mainImage != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Foto Principal:',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 8),
                Container(
                  height: 120,
                  width: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green, width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: _buildImage(_mainImage!, 120),
                  ),
                ),
                SizedBox(height: 8),
              ],
            ),

          // Resumo das fotos extras
          Row(
            children: [
              Text('Fotos extras: '),
              Badge(
                backgroundColor: Colors.blue,
                label: Text(
                  '${maisFotosLinks.length + novasFotos.length}',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),

          SizedBox(height: 16),

          ElevatedButton.icon(
            icon: Icon(Icons.photo_library),
            label: Text('Gerenciar Fotos'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.verdeEscuro1,
              foregroundColor: Colors.white,
            ),
            onPressed: () => _mostrarMaisFotosEditar(context),
          ),
        ],
      ),
    );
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
