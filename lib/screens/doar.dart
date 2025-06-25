import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:dotted_border/dotted_border.dart';

class Doar extends StatefulWidget {
  const Doar({Key? key}) : super(key: key);

  @override
  State<Doar> createState() => _CriarDoacaoPageState();
}

class _CriarDoacaoPageState extends State<Doar> {
  int _selectedIndex = 1;
  final TextEditingController nomeController = TextEditingController();
  String? categoriaSelecionada;
  String? ongSelecionada = 'Brinquedos do Bem';
  File? _imagemSelecionada;

  List<String> categorias = [];
  List<String> todasCategorias = ['Boneca', '+10 anos', '+2 anos', 'Pelúcia', 'Carro'];
  List<String> ongs = ['Brinquedos do Bem', 'ONG Alegria', 'Criança Feliz'];

  Future<void> _selecionarImagem() async {
    final ImagePicker picker = ImagePicker();
    final XFile? imagem = await picker.pickImage(source: ImageSource.gallery);
    if (imagem != null) {
      setState(() {
        _imagemSelecionada = File(imagem.path);
      });
    }
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _selectedIndex = index;
    });
    if (index == 0) {
      Navigator.pushNamed(context, '/inicio');
    } else if (index == 2) {
      Navigator.pushNamed(context, '/configuracoes');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 16),

              Stack(
                children: [
                  // Ícone de voltar (seta)
                  Positioned(
                    left: 0,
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

                  // Título DOAPEGO centralizado
                  Center(
                    child: Text(
                      'DOAPEGO',
                      style: const TextStyle(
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

              // Caixa branca com formulário
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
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
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                    Center(
                        child: GestureDetector(
                          onTap: _selecionarImagem,
                          child: DottedBorder(
                            color: Colors.grey.shade400,
                            dashPattern: [6, 3], // Tamanho dos traços e espaços
                            borderType: BorderType.RRect,
                            radius: const Radius.circular(12),
                            strokeWidth: 2.5,
                            child: Container(
                              width: 180,
                              height: 180,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: _imagemSelecionada != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.file(
                                        _imagemSelecionada!,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : Icon(
                                      Icons.add_a_photo_outlined,
                                      size: 40,
                                      color: Colors.grey.shade400,
                                    ),
                            ),
                          ),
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
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                              color: AppColors.cinzaEscuro,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: nomeController,
                            decoration: InputDecoration(
                              hintText: 'Ex. Boneca loira',
                              hintStyle: const TextStyle(
                                color: AppColors.cinzaClaro,
                                fontFamily: 'Poppins',
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppColors.cinzaClaro),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppColors.cinzaClaro),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppColors.cinzaClaro),
                              ),
                              filled: true,
                              fillColor: Colors.white,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            ),
                            keyboardType: TextInputType.emailAddress,
                            cursorColor: AppColors.cinzaEscuro,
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
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'Poppins',
                              color: AppColors.cinzaEscuro,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: AppColors.cinzaClaro),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                // Chips das categorias selecionadas
                                Expanded(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: categorias
                                          .map(
                                            (categoria) => Container(
                                              margin: const EdgeInsets.only(right: 8),
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(10),
                                                border: Border.all(color: AppColors.laranjaClaro),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    categoria,
                                                    style: const TextStyle(
                                                      fontFamily: 'Poppins',
                                                      color: AppColors.laranjaClaro,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  GestureDetector(
                                                    onTap: () {
                                                      setState(() {
                                                        categorias.remove(categoria);
                                                      });
                                                    },
                                                    child: const Icon(
                                                      Icons.close,
                                                      size: 16,
                                                      color: AppColors.laranjaClaro,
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
                                // Dropdown para adicionar categoria
                                DropdownButton<String>(
                                  icon: const Icon(Icons.arrow_drop_down, color: AppColors.cinzaClaro),
                                  underline: const SizedBox.shrink(), // remove underline
                                  hint: const SizedBox.shrink(), // sem texto
                                  items: todasCategorias
                                      .where((cat) => !categorias.contains(cat)) // só mostra as que ainda não foram escolhidas
                                      .map((categoria) {
                                    return DropdownMenuItem<String>(
                                      value: categoria,
                                      child: Text(
                                        categoria,
                                        style: const TextStyle(fontFamily: 'Poppins'),
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                  if (value != null) {
                                    if (categorias.length >= 1) {
                                      showDialog(
                                        context: context,
                                        builder: (context) {
                                          return Dialog(
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                            child: Padding(
                                              padding: const EdgeInsets.all(20),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  const Text(
                                                    'Atenção!',
                                                    style: TextStyle(
                                                      fontFamily: 'Poppins',
                                                      fontSize: 22,
                                                      fontWeight: FontWeight.bold,
                                                      color: AppColors.vermelhoClaro,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 12),
                                                  const Text(
                                                    'Você só pode escolher uma categoria!',
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontFamily: 'Poppins',
                                                      fontSize: 16,
                                                      color: AppColors.cinzaEscuro,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 20),
                                                  SizedBox(
                                                    width: double.infinity,
                                                    child: ElevatedButton(
                                                      onPressed: () => Navigator.of(context).pop(),
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: AppColors.verdeClaro,
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius: BorderRadius.circular(12),
                                                        ),
                                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                                        elevation: 0,
                                                      ),
                                                      child: const Text(
                                                        'OK',
                                                        style: TextStyle(
                                                          fontFamily: 'Poppins',
                                                          fontSize: 16,
                                                          color: Colors.white,
                                                          fontWeight: FontWeight.bold,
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

                      const SizedBox(height: 16),

                      // Dropdown de ONGs (parte atualizada)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Qual ONG deseja doar?',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Poppins',
                                color: AppColors.cinzaEscuro,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: ongSelecionada,
                            decoration: InputDecoration(// Adicionei o tamanho da fonte
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppColors.cinzaClaro),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppColors.cinzaClaro),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(color: AppColors.cinzaClaro),
                              ),
                              contentPadding: const EdgeInsets.symmetric( // Adicionei padding interno
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                            style: const TextStyle(
                              color: AppColors.cinzaEscuro,
                              fontFamily: 'Poppins',
                              fontSize: 16, // Tamanho igual ao hint
                            ),
                            items: ongs.map((String ong) {
                              return DropdownMenuItem<String>(
                                value: ong,
                                child: Text(
                                  ong,
                                  style: const TextStyle(
                                  color: AppColors.cinzaClaro, 
                                    fontFamily: 'Poppins',
                                    fontSize: 16, // Garantindo consistência
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                ongSelecionada = value;
                              });
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Texto de incentivo e botão DOAR
              Column(
                children: [
                  Text(
                    'Cada brinquedo doado é um sorriso garantido.\nVocê faz a diferença!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.cinzaClaro,
                      fontFamily: 'Poppins',
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 36),
                  SizedBox(
                  width: 180,
                  child: ElevatedButton(
                    onPressed: () {
                      // Aqui você pode colocar o showDialog
                      showDialog(
                  context: context,
                  barrierDismissible: false, // para não fechar clicando fora
                  builder: (context) {
                    return Dialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppColors.vermelhoClaro,
                              ),
                            ),
                            const SizedBox(height: 12),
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
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  elevation: 2,
                                ),
                                onPressed: () {
                                  Navigator.of(context).pop(); // fecha o pop-up
                                  Navigator.of(context).pop(); // opcional: volta para a tela anterior
                                },
                                child: const Text(
                                  'OK',
                                  style: TextStyle(
                                    fontFamily: 'Poppins',
                                    fontSize: 18,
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
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.vermelhoEscuro1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(38),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      elevation: 2,
                    ),
                    child: const Text(
                      'DOAR',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                        fontSize: 20,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                ],
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        height: 70,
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
          iconSize: 30,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: Icon(_selectedIndex == 0 ? Icons.home : Icons.home_outlined),
              label: 'Início',
            ),
            BottomNavigationBarItem(
              icon: Icon(_selectedIndex == 1 ? Icons.volunteer_activism : Icons.volunteer_activism_outlined),
              label: 'Doações',
            ),
            BottomNavigationBarItem(
              icon: Icon(_selectedIndex == 2 ? Icons.person : Icons.person_outline),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
