import 'dart:convert' show base64Encode;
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

class Doar extends StatefulWidget {
  const Doar({super.key});

  @override
  State<Doar> createState() => _CriarDoacaoPageState();
}

class _CriarDoacaoPageState extends State<Doar> {
  final _formKey = GlobalKey<FormState>();

  int _selectedIndex = 1;
  final TextEditingController nomeController = TextEditingController();

  // Alterado para armazenar os bytes da imagem para compatibilidade web
  Uint8List? _imagemBytes;

  // Variáveis para armazenar mensagens de erro dos campos sem validator do Form
  String? imagemErro;
  String? tokenDoUsuario; // variável global ou dentro do seu state
  String? nomeDaOngSelecionada;

  bool _showCategoriaError = false;
  List<Map<String, dynamic>> categorias = [];
  List<Map<String, dynamic>> categoriasSelecionadas = [];
  bool _showOngError = false;
  List<Map<String, dynamic>> ongs = [];
  bool _showNomeError = false;

  int? categoriaSelecionada;
  int? ongSelecionada;

  bool carregandoCategorias = true;
  bool carregandoOngs = true;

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
      Navigator.pushNamed(context, '/meuperfil');
    }
  }

  Future<void> carregarCategorias() async {
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('http://localhost:8080/categorias-doacao'),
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
        Uri.parse("http://localhost:8080/ongs"),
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
    final response = await http.get(
      Uri.parse("http://localhost:8080/categorias-doacao"),
    );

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
    final response = await http.get(Uri.parse("http://localhost:8080/ongs"));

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

  Future<void> _validarEEnviar() async {
    // 1️⃣ Atualiza flags de erro e validações básicas
    setState(() {
      _showCategoriaError = categoriasSelecionadas.isEmpty;
      _showOngError = ongSelecionada == null;
      _showNomeError = nomeController.text.trim().isEmpty;
      imagemErro =
          _imagemBytes != null ? null : 'Por favor, selecione uma imagem.';
    });

    // 2️⃣ Se tiver algum erro, não prossegue
    if (_showCategoriaError ||
        _showOngError ||
        _showNomeError ||
        imagemErro != null) {
      return;
    }

    // 3️⃣ Valida o formulário do Flutter
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final isCategoriaSelected = categoriasSelecionadas.isNotEmpty;
    final isImageSelected = _imagemBytes != null;

    if (!isFormValid || !isCategoriaSelected || !isImageSelected) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (_) => CustomPopup(
              title: "Erro!",
              message: "Por favor, preencha todos os campos obrigatórios.",
              type: PopupType.error,
              onConfirm: () => Navigator.of(context).pop(),
            ),
      );
      return;
    }

    // 4️⃣ Pega dados do usuário logado via token
    final token = await AuthService.getToken();
    if (token == null) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (_) => CustomPopup(
              title: "Erro!",
              message:
                  "Não foi possível identificar o usuário logado. Faça login novamente.",
              type: PopupType.error,
              onConfirm: () => Navigator.of(context).pop(),
            ),
      );
      return;
    }

    // Decodifica o token
    final decoded = JwtDecoder.decode(token);
    final usuarioLogadoEmail = decoded['email'];
    final idDoUsuarioLogado = decoded['id'];
    final nomeDoUsuarioLogado = decoded['nome'];

    // Nome da ONG
    final nomeDaOngSelecionada =
        ongs.firstWhere(
          (ong) => ong['id'] == ongSelecionada,
          orElse: () => {'nome': 'ONG desconhecida'},
        )['nome'];

    // 5️⃣ Upload da imagem e envio da doação
    try {
      // 1️⃣ Timestamp para o nome do arquivo
      final timestamp = DateTime.now().millisecondsSinceEpoch;

      // 2️⃣ Detecta a extensão correta a partir dos bytes da imagem
      String extension = 'jpg'; // fallback
      final mimeType = lookupMimeType('', headerBytes: _imagemBytes!);
      if (mimeType != null) {
        extension = mimeType.split('/').last;
        if (extension == 'jpeg') extension = 'jpg';
      }

      // 3️⃣ Nome do arquivo completo
      final fileName = 'doacoes/$idDoUsuarioLogado/$timestamp.$extension';

      // 4️⃣ Upload para o bucket 'tcc-images'
      await Supabase.instance.client.storage
          .from('tcc-images')
          .uploadBinary(fileName, _imagemBytes!);

      // 5️⃣ Pega URL pública
      final resultUrl = Supabase.instance.client.storage
          .from('tcc-images')
          .getPublicUrl(fileName);

      debugPrint('📸 URL da imagem no Supabase: $resultUrl');

      // 6️⃣ Monta os dados da doação
      final donationData = {
        "id": null,
        "nome": nomeController.text.trim(),
        "dataDoacao": DateTime.now().toIso8601String(),
        "status": "PENDENTE",
        "categoriaDoacao": categoriaSelecionada,
        "ong": {"id": ongSelecionada, "nome": nomeDaOngSelecionada},
        "usuario": {"id": idDoUsuarioLogado},
        "arquivosDoacao": [resultUrl],
      };

      // 7️⃣ Envia para sua API
      await DonationService.createDonation(donationData);

      // 8️⃣ Pop-up de sucesso
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (_) => CustomPopup(
              title: "Sucesso!",
              message:
                  "Solicitação de doação feita com sucesso! Aguarde a aprovação da ONG.",
              type: PopupType.success,
              onConfirm: () {
                Navigator.of(context).pop();
                Navigator.pushReplacementNamed(context, '/minhasdoacoes');
              },
            ),
      );
    } catch (e) {
      debugPrint("Erro ao criar doação: $e");
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (_) => CustomPopup(
              title: "Erro!",
              message: "Não foi possível salvar a doação. Tente novamente.",
              type: PopupType.error,
              onConfirm: () => Navigator.of(context).pop(),
            ),
      );
    }
  }

  Future<String?> uploadImagem(Uint8List imagemBytes, String userId) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'doacoes/$userId/$timestamp.jpg';

      // Faz o upload da imagem (não retorna error, só lança exceção se der errado)
      await Supabase.instance.client.storage
          .from('doacoes')
          .uploadBinary(fileName, imagemBytes);

      // Obtém a URL pública da imagem
      final publicUrl = Supabase.instance.client.storage
          .from('doacoes')
          .getPublicUrl(fileName);

      return publicUrl;
    } catch (e) {
      print('Erro no upload da imagem: $e');
      return null;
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
                                Expanded(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children:
                                          categoriasSelecionadas.map((
                                            categoria,
                                          ) {
                                            return Container(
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
                                                    categoria['nome'] ??
                                                        'Sem nome',
                                                    style: TextStyle(
                                                      fontFamily: 'Poppins',
                                                      color:
                                                          AppColors
                                                              .laranjaClaro,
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
                                                        categoriasSelecionadas
                                                            .remove(categoria);
                                                      });
                                                    },
                                                    child: Icon(
                                                      Icons.close,
                                                      size: screenWidth * 0.04,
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
                                SizedBox(width: screenWidth * 0.02),
                                DropdownButtonHideUnderline(
                                  child: DropdownButton<Map<String, dynamic>>(
                                    value: null,
                                    icon: Icon(
                                      Icons.arrow_drop_down,
                                      color: AppColors.cinzaClaro,
                                      size: screenWidth * 0.06,
                                    ),
                                    underline: const SizedBox.shrink(),
                                    onChanged: (categoria) {
                                      if (categoriasSelecionadas.isEmpty) {
                                        setState(() {
                                          categoriasSelecionadas.add(
                                            categoria!,
                                          );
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
                                                        ).pop(), // fecha o popup
                                                onCancel:
                                                    () =>
                                                        Navigator.of(
                                                          context,
                                                        ).pop(), // opcional, fecha também
                                              ),
                                        );
                                      }
                                    },
                                    items:
                                        categorias
                                            .where(
                                              (cat) =>
                                                  !categoriasSelecionadas
                                                      .contains(cat),
                                            )
                                            .map((categoria) {
                                              return DropdownMenuItem<
                                                Map<String, dynamic>
                                              >(
                                                value: categoria,
                                                child: Text(
                                                  categoria['nome'] ??
                                                      'Sem nome',
                                                  style: TextStyle(
                                                    fontFamily: 'Poppins',
                                                    fontSize:
                                                        screenWidth * 0.04,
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
                                        nomeDaOngSelecionada =
                                            ongs.firstWhere(
                                              (ong) => ong['id'] == value,
                                              orElse:
                                                  () => {
                                                    "nome": "Desconhecida",
                                                  },
                                            )['nome'];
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
