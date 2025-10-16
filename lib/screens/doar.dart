import 'dart:convert' show base64Encode;
import '../config.dart';
import 'package:http/http.dart' as http;
import 'package:app_doapego/screens/home.dart' hide Ong;
import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io'; // Apenas para iOS, Android, Desktop
import 'package:flutter/foundation.dart'
    show Uint8List, kIsWeb; // Import para checar se é web
import 'package:dotted_border/dotted_border.dart';
import 'package:app_doapego/utils/custom_bottom_navbar.dart';
import 'package:app_doapego/widgets/custom_popup.dart';
import 'package:app_doapego/services/donationservice.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:app_doapego/services/authservice.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_doapego/widgets/upload_foto.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:mime/mime.dart';
import 'package:intl/intl.dart';
import 'package:http_parser/http_parser.dart';
import 'package:jwt_decode/jwt_decode.dart';

class Doar extends StatefulWidget {
  final String? ongId;

  const Doar({Key? key, this.ongId}) : super(key: key);

  @override
  State<Doar> createState() => _CriarDoacaoPageState();
}

class _CriarDoacaoPageState extends State<Doar> {
  final _formKey = GlobalKey<FormState>();
  XFile? imagemPrincipal;
  int _selectedIndex = 1;
  final TextEditingController nomeController = TextEditingController();

  // foto principal
  List<XFile> maisFotosLinks = []; // fotos adicionais
  String? imagemErro;

  // Variáveis auxiliares
  String? tokenDoUsuario;
  String? nomeDaOngSelecionada;
  bool _isLoading = false;
  bool _showCategoriaError = false;
  List<Map<String, dynamic>> categorias = [];
  List<Map<String, dynamic>> categoriasSelecionadas = [];
  bool _showOngError = false;
  List<Map<String, dynamic>> ongs = [];
  bool _showNomeError = false;
  Map<String, dynamic>? categoriaSelecionada;
  int? ongSelecionada;
  int? enderecoOngSelecionado;
  int? usuarioId;
  bool carregandoCategorias = true;
  bool carregandoOngs = true;
  int? _ongIdSelecionada;
  String? _nomeOngSelecionada;
  String? _ongIdArgumento; // id que veio da tela anterior
  bool _dadosIniciados = false;
  bool _isPageLoading = true;

  // 🎯 ADICIONE ESTAS 3 FUNÇÕES NO FINAL DA SUA CLASSE, ANTES DO "}"

  // Função para mostrar erro
  Future<void> _mostrarErro(String mensagem) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => CustomPopup(
            title: "OPS!",
            message: mensagem,
            type: PopupType.error,
            onConfirm: () => Navigator.of(context).pop(),
          ),
    );
  }

  // Função para mostrar sucesso
  Future<void> _mostrarSucesso(String mensagem) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => CustomPopup(
            title: "Sucesso!",
            message: mensagem,
            type: PopupType.success,
            onConfirm: () {
              Navigator.of(context).pop(); // fecha o popup
              Navigator.pushReplacementNamed(context, '/minhasdoacoes');
            },
          ),
    );
  }

  // Função para limpar formulário
  // Função para limpar formulário - VERSÃO MELHORADA
  void _limparFormulario() {
    nomeController.clear();
    setState(() {
      imagemPrincipal = null;
      maisFotosLinks.clear();
      categoriaSelecionada = null;
      enderecoOngSelecionado = null;
      _isLoading = false;
    });

    _mostrarSucesso("Doação cadastrada com sucesso!");
  }

  // 🚀 Função que será chamada no botão DOAR
  Future<void> _validarEEnviar() async {
    if (!_formKey.currentState!.validate()) return;

    if (usuarioId == null) {
      _mostrarErro("Usuário não carregado!");
      return;
    }
    if (enderecoOngSelecionado == null) {
      _mostrarErro("Endereço da ONG não selecionado!");
      return;
    }
    if (categoriaSelecionada == null) {
      _mostrarErro("Categoria não selecionada!");
      return;
    }

    // 🎯 **CORREÇÃO: Verificar se já tem fotos selecionadas**
    final List<XFile> todasAsFotos = [];

    // Adiciona a imagem principal se existir
    if (imagemPrincipal != null) {
      todasAsFotos.add(imagemPrincipal!);
    }

    // Adiciona as fotos adicionais
    todasAsFotos.addAll(maisFotosLinks);

    // 🎯 **CORREÇÃO: Se não tem fotos, pede para selecionar**
    if (todasAsFotos.isEmpty) {
      final ImagePicker picker = ImagePicker();
      final List<XFile> imagens = await picker.pickMultiImage();

      if (imagens.isEmpty) {
        _mostrarErro("Por favor, selecione pelo menos uma foto!");
        return;
      }
      todasAsFotos.addAll(imagens);
    }

    setState(() => _isLoading = true);

    try {
      // 🎯 DEBUG: Verificar TODAS as imagens que serão enviadas
      print('🖼️ TOTAL de imagens a serem enviadas: ${todasAsFotos.length}');
      for (var img in todasAsFotos) {
        print('   - ${img.name} (${img.path})');
      }

      // 🔥 AGORA ENVIA TODAS AS FOTOS (as que já estavam + as novas se necessário)
      final response = await createDonationMultipart(
        nome: nomeController.text.trim(),
        usuarioId: usuarioId!,
        ongId: ongSelecionada!,
        enderecoOngId: enderecoOngSelecionado!,
        categoriaDoacaoId: categoriaSelecionada!['id'] as int,
        fotos: todasAsFotos, // ✅ Envia TODAS as fotos
      );

      if (response.statusCode == 201) {
        print('✅ DOAÇÃO CADASTRADA COM SUCESSO!');
        _mostrarSucesso("Doação cadastrada com sucesso!");
        _limparFormulario();
      } else {
        print('❌ Erro ${response.statusCode}: ${response.body}');
        _mostrarErro("Erro ao cadastrar doação: ${response.statusCode}");
      }
    } catch (e) {
      print('❌ Erro catch: $e');
      _mostrarErro("Erro inesperado: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _selecionarImagem() async {
    final ImagePicker picker = ImagePicker();
    final XFile? imagem = await picker.pickImage(source: ImageSource.gallery);

    if (imagem != null) {
      setState(() {
        imagemPrincipal = imagem;
        imagemErro = null; // limpa erro ao selecionar imagem
      });
    }
  } // ✅ Fecha a função aqui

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
      Navigator.pushNamed(context, '/meuperfil');
    }
  }

  Future<void> carregarCategorias() async {
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/categorias-doacao'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final jsonMap =
            jsonDecode(response.body) as Map<String, dynamic>; // é um Map
        final lista =
            jsonMap['items'] as List; // pega a lista dentro de 'items'

        setState(() {
          categorias = lista.map((e) => e as Map<String, dynamic>).toList();
        });
      } else {
        print("Erro ao buscar categorias: ${response.statusCode}");
      }
    } catch (e) {
      print("Erro ao carregar categorias: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    categoriasSelecionadas = [];

    // 🔽 INICIA O CARREGAMENTO
    _inicializarDados();
  }

  // 🔽 NOVO MÉTODO PARA INICIALIZAR DADOS
  Future<void> _inicializarDados() async {
    try {
      setState(() {
        _isPageLoading = true;
      });

      await carregarCategorias();
      await carregarUsuario();

      if (widget.ongId != null) {
        print("✅ ONG ID recebida via constructor: ${widget.ongId}");
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        carregarOngs();
      });
    } catch (e) {
      print("Erro na inicialização: $e");
    } finally {
      setState(() {
        _isPageLoading = false;
      });
    }
  }

  Future<void> carregarOngs() async {
    setState(() {
      carregandoOngs = true;
    });

    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse("$baseUrl/ongs"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(utf8.decode(response.bodyBytes));
        final listaOngs = List<Map<String, dynamic>>.from(data["items"]);
        final ongsAtivas =
            listaOngs.where((ong) => ong["statusOng"] == "ATIVO").toList();

        setState(() {
          ongs = ongsAtivas;
          carregandoOngs = false;
        });

        // Seleciona a ONG se veio via constructor
        if (widget.ongId != null) {
          _selecionarOngPorId(widget.ongId!, ongsAtivas);
        }
      } else {
        print("❌ Erro ao buscar ONGs: ${response.statusCode}");
        setState(() {
          carregandoOngs = false;
        });
      }
    } catch (e) {
      print("💥 Erro ao carregar ONGs: $e");
      setState(() {
        carregandoOngs = false;
      });
    }
  }

  void _selecionarOngPorId(String ongId, List<Map<String, dynamic>> ongsList) {
    try {
      final ongMap = ongsList.firstWhere(
        (ong) => ong['id'].toString() == ongId,
      );

      print("✅ ONG pré-selecionada: ${ongMap['nome']} (id: ${ongMap['id']})");

      setState(() {
        ongSelecionada = int.tryParse(ongMap['id'].toString());
        nomeDaOngSelecionada = ongMap['nome'];
      });

      if (ongSelecionada != null) {
        carregarEnderecoOng(ongSelecionada!);
      }
    } catch (e) {
      print("⚠️ ONG com ID $ongId não encontrada na lista!");
    }
  }

  Future<void> _fetchCategorias() async {
    final response = await http.get(Uri.parse("$baseUrl/categorias-doacao"));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      setState(() {
        categorias =
            (data as List).map((e) => e as Map<String, dynamic>).toList();
        carregandoCategorias = false;
      });
    }
  }

  Future<void> _fetchOngs() async {
    final response = await http.get(Uri.parse("$baseUrl/ongs"));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);

      setState(() {
        ongs = data.cast<Map<String, dynamic>>(); // 👈 aqui está o cast correto
        carregandoOngs = false;
      });
    } else {
      // tratar erro de conexão, se quiser
      carregandoOngs = false;
    }
  }

  Future<void> carregarEnderecoOng(int ongId) async {
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('$baseUrl/enderecos-ong?ongId=$ongId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final List<dynamic> itens = data['items'];
        if (itens.isNotEmpty) {
          setState(() {
            enderecoOngSelecionado = itens[0]['id']; // pega o primeiro endereço
          });
        } else {
          print("Nenhum endereço encontrado para a ONG $ongId");
        }
      } else {
        print("Erro ao buscar endereço: ${response.statusCode}");
      }
    } catch (e) {
      print("Erro ao carregar endereço da ONG: $e");
    }
  }

  Future<void> carregarUsuario() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    if (token == null) return;

    Map<String, dynamic> payload = Jwt.parseJwt(token);
    setState(() {
      usuarioId = payload['id'];
    });

    debugPrint('Usuário ID do token: $usuarioId');
  }

  Future<void> carregarOngDoUsuario(int usuarioId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');

    final response = await http.get(
      Uri.parse("$baseUrl/ongs?usuarioId=$usuarioId"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final ongId = data['id'];
      print("ONG ID carregado: $ongId");

      // 👉 aqui você decide o que fazer com esse ongId
      // exemplo: carregarEnderecos(ongId);
    } else {
      print("Erro ao buscar ONG do usuário: ${response.body}");
    }
  }

  Future<http.Response> createDonationMultipart({
    required String nome,
    required int usuarioId,
    required int ongId,
    required int enderecoOngId,
    required int categoriaDoacaoId,
    List<XFile>? fotos,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');

    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/doacoes'));

    request.headers['Authorization'] = 'Bearer $token';

    // ✅ CAMPOS NORMAIS - CORRETOS
    request.fields['nome'] = nome;
    request.fields['usuarioId'] = usuarioId.toString();
    request.fields['ongId'] = ongId.toString();
    request.fields['enderecoOngId'] = enderecoOngId.toString();
    request.fields['categoriaDoacaoId'] = categoriaDoacaoId.toString();

    // 🎯 **CORREÇÃO DAS FOTOS** - Vamos debugar e corrigir
    print('📸 Número de fotos a serem enviadas: ${fotos?.length ?? 0}');

    // Fotos (opcionais) - VERSÃO CORRIGIDA
    if (fotos != null && fotos.isNotEmpty) {
      for (final XFile foto in fotos) {
        try {
          print('📤 Processando foto: ${foto.name}');
          final bytes = await foto.readAsBytes();
          print('📁 Tamanho da foto: ${bytes.length} bytes');

          // 🔥 CORREÇÃO: Garantir que o campo seja 'fotos' (plural)
          final multipartFile = http.MultipartFile.fromBytes(
            'fotos', // ✅ NOME EXATO que seu backend espera
            bytes,
            filename: 'foto_${DateTime.now().millisecondsSinceEpoch}.jpg',
          );

          request.files.add(multipartFile);
          print('✅ Foto adicionada à requisição');
        } catch (e) {
          print('❌ Erro ao processar foto ${foto.name}: $e');
        }
      }
    } else {
      print('⚠️ Nenhuma foto para enviar');
    }

    // 🎯 DEBUG: Verificar a requisição antes de enviar
    print('📦 Requisição Multipart criada:');
    print('   Campos: ${request.fields}');
    print('   Arquivos: ${request.files.length}');

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('📡 Resposta do servidor:');
      print('   Status: ${response.statusCode}');
      print('   Body: ${response.body}');

      return response;
    } catch (e) {
      print('❌ Erro ao enviar requisição: $e');
      rethrow;
    }
  }

  final supabase = Supabase.instance.client;

  // 🔽 MÉTODO PARA TELA DE LOADING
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

  @override
  Widget build(BuildContext context) {
    if (_isPageLoading) {
      return _buildLoadingScreen();
    }
    final OutlineInputBorder defaultOutlineInputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.cinzaClaro),
    );

    final screenWidget = MediaQuery.of(context).size.width;
    final buttonWidth = screenWidget * 0.40;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final horizontalPadding = screenWidth * 0.04;
    final verticalSpacing = screenHeight * 0.02;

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
                                imagemPrincipal != null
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
                                        child: FutureBuilder<Uint8List>(
                                          future:
                                              imagemPrincipal?.readAsBytes(),
                                          builder: (context, snapshot) {
                                            if (snapshot.connectionState !=
                                                ConnectionState.done) {
                                              return const CircularProgressIndicator();
                                            }
                                            if (!snapshot.hasData) {
                                              return const Icon(Icons.error);
                                            }
                                            return Image.memory(snapshot.data!);
                                          },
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
                            if (imagemPrincipal != null)
                              FutureBuilder<Uint8List>(
                                future: imagemPrincipal!.readAsBytes(),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                          ConnectionState.done &&
                                      snapshot.hasData) {
                                    return Stack(
                                      children: [
                                        // Imagem principal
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

                                        // Botão excluir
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
                                                  imagemPrincipal = null;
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
                                        child: CircularProgressIndicator(
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                AppColors.cinzaClaro,
                                              ),
                                        ),
                                      ),
                                    );
                                  }
                                },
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
                                        child: CircularProgressIndicator(
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                AppColors.cinzaClaro,
                                              ),
                                        ),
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
                          if (_showNomeError)
                            Padding(
                              padding: EdgeInsets.only(
                                top: verticalSpacing * 0.5,
                                left: horizontalPadding,
                              ),
                              child: Text(
                                'Por favor, insira o nome do brinquedo.',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: screenWidth * 0.035,
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Categoria do brinquedo - VERSÃO CORRIGIDA
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Categoria do brinquedo',
                            style: TextStyle(
                              fontSize: 16,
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
                              border: Border.all(color: AppColors.cinzaClaro),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                // Chip da categoria selecionada - CORRIGIDO
                                if (categoriaSelecionada != null) ...[
                                  Expanded(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: screenWidth * 0.03,
                                        vertical: screenWidth * 0.015,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: AppColors.laranjaClaro,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              categoriaSelecionada!['nome'] ??
                                                  'Sem nome',
                                              style: TextStyle(
                                                fontFamily: 'Poppins',
                                                color: AppColors.laranjaClaro,
                                                fontSize: screenWidth * 0.035,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              maxLines: 1,
                                            ),
                                          ),
                                          SizedBox(width: screenWidth * 0.01),
                                          GestureDetector(
                                            onTap: () {
                                              setState(() {
                                                categoriaSelecionada = null;
                                              });
                                            },
                                            child: Container(
                                              padding: EdgeInsets.all(4),
                                              child: Icon(
                                                Icons.close,
                                                size: screenWidth * 0.04,
                                                color: AppColors.laranjaClaro,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: screenWidth * 0.02),
                                ] else
                                  Expanded(
                                    child: SizedBox(),
                                  ), // Espaço vazio expansível quando não há chip
                                // DropdownButton sempre à direita
                                DropdownButtonHideUnderline(
                                  child: DropdownButton<Map<String, dynamic>>(
                                    value: null,
                                    icon: Icon(
                                      Icons.arrow_drop_down,
                                      color: AppColors.cinzaClaro,
                                      size: screenWidth * 0.06,
                                    ),
                                    onChanged: (categoria) {
                                      if (categoria != null) {
                                        if (categoriaSelecionada == null) {
                                          setState(() {
                                            categoriaSelecionada = categoria;
                                            _showCategoriaError = false;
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
                                                ),
                                          );
                                        }
                                      }
                                    },
                                    items:
                                        categorias.map((categoria) {
                                          return DropdownMenuItem<
                                            Map<String, dynamic>
                                          >(
                                            value: categoria,
                                            child: Text(
                                              categoria['nome'] ?? 'Sem nome',
                                              style: TextStyle(
                                                fontFamily: 'Poppins',
                                                fontSize: screenWidth * 0.04,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_showCategoriaError)
                            Padding(
                              padding: EdgeInsets.only(
                                top: verticalSpacing * 0.5,
                                left: horizontalPadding,
                              ),
                              child: Text(
                                'Por favor, selecione uma categoria.',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: screenWidth * 0.035,
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Seleção da ONG
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Qual ONG deseja doar?',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                              color: AppColors.cinzaEscuro,
                            ),
                          ),
                          SizedBox(height: verticalSpacing * 0.5),
                          carregandoOngs
                              ? Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.cinzaClaro,
                                  ),
                                ),
                              )
                              : Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: horizontalPadding * 0.75,
                                  vertical: verticalSpacing * 0.5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(
                                    color: AppColors.cinzaClaro,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<int>(
                                    value: ongSelecionada,
                                    icon: Icon(
                                      Icons.arrow_drop_down,
                                      color: AppColors.cinzaClaro,
                                      size: screenWidth * 0.06,
                                    ),
                                    isExpanded: true,
                                    onChanged: (value) {
                                      if (value == null) return;

                                      setState(() {
                                        ongSelecionada = value;
                                        _showOngError = false;

                                        final ongMap = ongs.firstWhere(
                                          (ong) =>
                                              ong['id'].toString() ==
                                              value.toString(),
                                          orElse:
                                              () => {"nome": "Desconhecida"},
                                        );
                                        nomeDaOngSelecionada = ongMap['nome'];
                                      });

                                      carregarEnderecoOng(value);
                                    },

                                    items:
                                        ongs.map((ong) {
                                          // Garante que o valor seja int
                                          final ongId = int.tryParse(
                                            ong['id'].toString(),
                                          );
                                          return DropdownMenuItem<int>(
                                            value: ongId,
                                            child: Text(
                                              ong['nome'] ?? 'Sem nome',
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontFamily: 'Poppins',
                                                color: AppColors.cinzaEscuro2,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                  ),
                                ),
                              ),
                          if (_showOngError)
                            Padding(
                              padding: EdgeInsets.only(
                                top: verticalSpacing * 0.5,
                                left: horizontalPadding,
                              ),
                              child: Text(
                                'Por favor, selecione uma ONG.',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: screenWidth * 0.035,
                                ),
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
                  onPressed:
                      _isLoading
                          ? null
                          : _validarEEnviar, // 👈 chama sua função
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.vermelhoEscuro1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(40),
                    ),
                    padding: EdgeInsets.zero,
                    elevation: 2,
                  ),
                  child:
                      _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Center(
                            child: Text(
                              'DOAR',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                                fontSize: 24,
                                color: Colors.white,
                                height: 1.2,
                              ),
                            ),
                          ),
                ),
              ),
              const SizedBox(height: 24),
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
