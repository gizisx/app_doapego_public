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

class Doar extends StatefulWidget {
  const Doar({super.key});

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

  // Variáveis para armazenar mensagens de erro dos campos sem validator do Form
  String? tokenDoUsuario; // variável global ou dentro do seu state
  String? nomeDaOngSelecionada;

  bool _isLoading = false;
  bool _showCategoriaError = false;
  List<Map<String, dynamic>> categorias = [];
  List<Map<String, dynamic>> categoriasSelecionadas = [];
  bool _showOngError = false;
  List<Map<String, dynamic>> ongs = [];
  bool _showNomeError = false;

  Map<String, dynamic>? categoriaSelecionada; // só uma categoria
  int? ongSelecionada;
  int? enderecoOngSelecionado;
  int? usuarioId;

  bool carregandoCategorias = true;
  bool carregandoOngs = true;

  Future<void> _selecionarImagem() async {
    final ImagePicker picker = ImagePicker();
    final XFile? imagem = await picker.pickImage(source: ImageSource.gallery);

    if (imagem != null) {
      setState(() {
        imagemPrincipal = imagem; // atribui o XFile diretamente
        imagemErro = null; // limpa erro ao selecionar imagem
      });
    }
  }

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

        // pegar a lista dentro de "items"
        final listaOngs = List<Map<String, dynamic>>.from(data["items"]);

        // opcional: filtrar apenas ONGs ativas
        final ongsAtivas =
            listaOngs.where((ong) => ong["statusOng"] == "ATIVO").toList();

        setState(() {
          ongs = ongsAtivas;
          carregandoOngs = false;
        });
      } else {
        print("Erro ao buscar ONGs: ${response.statusCode}");
        setState(() {
          carregandoOngs = false;
        });
      }
    } catch (e) {
      print("Erro: $e");
      setState(() {
        carregandoOngs = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    categoriasSelecionadas = [];
    carregarCategorias();
    carregandoOngs = true;
    carregarOngs(); // só essa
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

  static Future<http.StreamedResponse> createDonation({
    required String nome,
    required int usuarioId,
    required int ongId,
    required int enderecoOngId,
    required int categoriaDoacaoId,
    required XFile imagemPrincipal,
    required List<XFile> imagensExtras,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final token = await prefs.getString('jwt_token');

    var uri = Uri.parse('$baseUrl/doacoes');
    var request = http.MultipartRequest('POST', uri);

    // Campos normais
    request.fields['nome'] = nome;
    request.fields['usuarioId'] = usuarioId.toString();
    request.fields['ongId'] = ongId.toString();
    request.fields['enderecoOngId'] = enderecoOngId.toString();
    request.fields['categoriaDoacaoId'] = categoriaDoacaoId.toString();

    // Foto principal
    request.files.add(
      await http.MultipartFile.fromPath(
        'fotos', // 👈 nome do campo aceito pelo backend
        imagemPrincipal.path,
      ),
    );

    // Fotos extras
    for (var foto in imagensExtras) {
      request.files.add(await http.MultipartFile.fromPath('fotos', foto.path));
    }

    // Headers com token
    request.headers['Authorization'] = 'Bearer $token';

    return await request.send(); // retorna o response streamado
  }

  Future<void> _validarEEnviar() async {
    setState(() => _isLoading = true);

    // Validar campos obrigatórios
    _showCategoriaError = categoriaSelecionada == null;
    _showOngError = ongSelecionada == null;
    _showNomeError = nomeController.text.trim().isEmpty;
    imagemErro =
        imagemPrincipal != null ? null : 'Por favor, selecione uma imagem.';

    if (_showCategoriaError ||
        _showOngError ||
        _showNomeError ||
        imagemErro != null) {
      setState(() => _isLoading = false);
      return;
    }
    if (imagemPrincipal == null) {
      setState(() => _isLoading = false);
      imagemErro = "Selecione uma imagem principal";
      return;
    }

    final isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid) {
      setState(() => _isLoading = false);
      return;
    }

    final token = await AuthService.getToken();
    final usuarioId = await AuthService.getUserId();
    if (usuarioId == null) {
      setState(() => _isLoading = false);
      showDialog(
        context: context,
        builder:
            (_) => CustomPopup(
              title: "Erro",
              message: "Não foi possível identificar o usuário logado.",
              type: PopupType.error,
              onConfirm: () => Navigator.of(context).pop(),
            ),
      );
      return; // interrompe a execução
    }

    // Montar payload
    final response = await createDonation(
      nome: nomeController.text.trim(),
      usuarioId: usuarioId,
      ongId: ongSelecionada!,
      enderecoOngId: enderecoOngSelecionado!,
      categoriaDoacaoId: categoriaSelecionada!['id'],
      imagemPrincipal: XFile(imagemPrincipal!.path),
      imagensExtras: maisFotosLinks,
    );

    try {
      // 🔍 Logs de depuração antes de enviar
      print(
        "📤 JSON que vai pro backend: $createDonation(nome: nome, usuarioId: usuarioId, ongId: ongId, enderecoOngId: enderecoOngId, categoriaDoacaoId: categoriaDoacaoId, imagemPrincipal: imagemPrincipal, imagensExtras: imagensExtras)",
      );
      print("📦 Categoria escolhida: $categoriaSelecionada");
      print("📦 ONG escolhida: $ongSelecionada");
      print("📦 Endereço ONG ID: $enderecoOngSelecionado");
      print("📦 Usuario ID: $usuarioId");

      debugPrint('📦 Dados da doação que será enviada:');
      debugPrint('Nome do brinquedo: ${nomeController.text.trim()}');
      debugPrint('Categoria ID: $categoriaSelecionada');
      debugPrint('ONG ID: $ongSelecionada');
      debugPrint('EnderecoOngId: $enderecoOngSelecionado');
      debugPrint('Usuario ID: $usuarioId');

      final responseBody = await response.stream.bytesToString();

      print("📥 Resposta bruta: $responseBody");

      if (response.statusCode == 201) {
        Navigator.pushNamed(context, '/sucesso');
      } else {
        print("Erro: ${response.statusCode}");
        print(await response.stream.bytesToString());
      }

      if (response.statusCode == 201) {
        Navigator.pushNamed(context, '/sucesso');
      } else {
        final responseBody = await response.stream.bytesToString();
        print("Erro: ${response.statusCode} - $responseBody");
        showDialog(
          context: context,
          builder:
              (_) => CustomPopup(
                title: "Erro",
                message: "Não foi possível enviar a doação. Tente novamente.",
                type: PopupType.error,
                onConfirm: () => Navigator.pop(context),
              ),
        );
      }
    } catch (e) {
      print("Erro ao enviar doação: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> criarDoacao() async {
    final url = Uri.parse("$baseUrl/doacoes"); // usa seu baseUrl

    var request = http.MultipartRequest('POST', url);

    // Campos normais
    request.fields['nome'] = nomeController.text.trim();
    request.fields['usuarioId'] = usuarioId.toString();
    request.fields['ongId'] = ongSelecionada.toString();
    request.fields['enderecoOngId'] = enderecoOngSelecionado.toString();
    request.fields['categoriaDoacaoId'] =
        categoriaSelecionada?['id'].toString() ?? "";

    // Foto principal
    if (imagemPrincipal != null) {
      final bytes = await imagemPrincipal!.readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes(
          'arquivosDoacao', // nome do campo → confirma com backend
          bytes,
          filename: "principal.jpg",
          contentType: MediaType('image', 'jpeg'),
        ),
      );
    }

    // Fotos adicionais
    for (var foto in maisFotosLinks) {
      final bytes = await File(foto.path).readAsBytes();
      request.files.add(
        http.MultipartFile.fromBytes(
          'arquivosDoacao',
          bytes,
          filename: "extra.jpg",
          contentType: MediaType('image', 'jpeg'),
        ),
      );
    }

    // Enviar
    final response = await request.send();

    if (response.statusCode == 200 || response.statusCode == 201) {
      print("Doação criada com sucesso!");
    } else {
      print("Erro ao criar doação: ${response.statusCode}");
    }
  }

  @override
  Widget build(BuildContext context) {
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
                                        child: CircularProgressIndicator(),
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

                      // Categoria do brinquedo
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
                                // chip mostrando a categoria escolhida
                                Expanded(
                                  child:
                                      categoriaSelecionada != null
                                          ? Container(
                                            margin: EdgeInsets.only(
                                              right: screenWidth * 0.02,
                                            ),
                                            padding: EdgeInsets.symmetric(
                                              horizontal: screenWidth * 0.03,
                                              vertical: screenWidth * 0.015,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                color: AppColors.laranjaClaro,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  categoriaSelecionada!['nome'] ??
                                                      'Sem nome',
                                                  style: TextStyle(
                                                    fontFamily: 'Poppins',
                                                    color:
                                                        AppColors.laranjaClaro,
                                                    fontSize:
                                                        screenWidth * 0.035,
                                                  ),
                                                ),
                                                SizedBox(
                                                  width: screenWidth * 0.01,
                                                ),
                                                GestureDetector(
                                                  onTap: () {
                                                    setState(() {
                                                      categoriaSelecionada =
                                                          null;
                                                    });
                                                  },
                                                  child: Icon(
                                                    Icons.close,
                                                    size: screenWidth * 0.04,
                                                    color:
                                                        AppColors.laranjaClaro,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                          : SizedBox(), // se não tiver categoria, não mostra nada
                                ),
                                SizedBox(width: screenWidth * 0.02),
                                DropdownButtonHideUnderline(
                                  child: DropdownButton<Map<String, dynamic>>(
                                    value:
                                        null, // sempre null -> dropdown só serve pra escolher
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
                              ? Center(child: CircularProgressIndicator())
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
                                      setState(() {
                                        ongSelecionada = value;

                                        // pegar a ONG selecionada no map
                                        final ongSelecionadaMap = ongs
                                            .firstWhere(
                                              (ong) => ong['id'] == value,
                                              orElse:
                                                  () => {
                                                    "id": 0,
                                                    "nome": "Desconhecida",
                                                    "enderecoOngId": null,
                                                  },
                                            );

                                        nomeDaOngSelecionada =
                                            ongSelecionadaMap['nome'];
                                        enderecoOngSelecionado =
                                            ongSelecionadaMap['enderecoOngId'];

                                        _showOngError = false;
                                      });
                                    },
                                    items:
                                        ongs.map((ong) {
                                          return DropdownMenuItem<int>(
                                            value: ong['id'],
                                            child: Text(
                                              ong['nome'] ?? 'Sem nome',
                                              style: const TextStyle(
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
                          : _validarEEnviar, // desabilita enquanto carrega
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
