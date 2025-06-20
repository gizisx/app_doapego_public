import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class FazerDoacao extends StatefulWidget {
  const FazerDoacao({Key? key}) : super(key: key);

  @override
  State<FazerDoacao> createState() => _CriarDoacaoPageState();
}

class _CriarDoacaoPageState extends State<FazerDoacao> {
  int _selectedIndex = 1;
  final TextEditingController nomeController = TextEditingController();
  String? categoriaSelecionada;
  String? ongSelecionada;
  File? _imagemSelecionada;

  List<String> categorias = ['Boneca', '+10 anos'];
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
        child: Column(
          children: [
            const SizedBox(height: 16),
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
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      GestureDetector(
                        onTap: _selecionarImagem,
                        child: Container(
                          height: 150,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            border: Border.all(color: Colors.grey.shade400, style: BorderStyle.solid, width: 1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: _imagemSelecionada != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    _imagemSelecionada!,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: 150,
                                  ),
                                )
                              : Center(
                                  child: Icon(Icons.add_a_photo_outlined, size: 40, color: Colors.grey),
                                ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Nome do brinquedo
                      TextField(
                        controller: nomeController,
                        style: const TextStyle(fontFamily: 'Poppins'),
                        decoration: const InputDecoration(
                          labelText: 'Nome do brinquedo',
                          hintText: 'Boneca loira',
                          border: OutlineInputBorder(),
                          labelStyle: TextStyle(fontFamily: 'Poppins'),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Categorias
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Wrap(
                          spacing: 8,
                          children: categorias
                              .map(
                                (categoria) => Chip(
                                  label: Text(
                                    categoria,
                                    style: const TextStyle(fontFamily: 'Poppins'),
                                  ),
                                  backgroundColor: categoria == '+10 anos'
                                      ? const Color(0xFFFFCC80)
                                      : const Color(0xFFFFE0B2),
                                  deleteIcon: const Icon(Icons.close, size: 18),
                                  onDeleted: () {
                                    setState(() {
                                      categorias.remove(categoria);
                                    });
                                  },
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Dropdown de ONGs
                      DropdownButtonFormField<String>(
                        value: ongSelecionada,
                        decoration: const InputDecoration(
                          labelText: 'Qual ONG deseja doar?',
                          border: OutlineInputBorder(),
                          labelStyle: TextStyle(fontFamily: 'Poppins'),
                        ),
                        items: ongs.map((String ong) {
                          return DropdownMenuItem<String>(
                            value: ong,
                            child: Text(ong, style: const TextStyle(fontFamily: 'Poppins')),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            ongSelecionada = value;
                          });
                        },
                      ),
                      const SizedBox(height: 24),

                      // Texto de incentivo
                      Center(
                        child: Text(
                          'Cada brinquedo doado é um sorriso garantido.\nVocê faz a diferença!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Botão DOAR
                      Center(
                        child: SizedBox(
                          width: 180,
                          child: ElevatedButton(
                            onPressed: () {
                              // ação ao clicar em DOAR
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
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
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
