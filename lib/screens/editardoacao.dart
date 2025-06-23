import 'package:flutter/material.dart';
import 'package:app_doapego/utils/colors.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class EditarDoacao extends StatefulWidget {
  const EditarDoacao({Key? key}) : super(key: key);

  @override
  State<EditarDoacao> createState() => _EditarDoacaoState();
}

class _EditarDoacaoState extends State<EditarDoacao> {
  int _selectedIndex = 1;
  final TextEditingController nomeController = TextEditingController(text: 'Pelúcia de cabra');
  List<String> categorias = ['Boneca'];
  String? ongSelecionada = 'Brinquedos do Bem';
  List<File> imagensSelecionadas = [];

  List<String> todasCategorias = ['Boneca', '+10 anos', '+2 anos', 'Pelúcia', 'Carro'];
  List<String> ongs = ['Brinquedos do Bem', 'ONG Alegria', 'Criança Feliz'];

  List<dynamic> maisFotosLinks = [
    'https://i.ebayimg.com/images/g/qvEAAOSwm15jtyYM/s-l1200.jpg',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQJ1hLeR-ShTucI2meV7cDKBlsY0XxruIBRudhBYjNiPaVbsCGpd0HaB6ZbtKvoLaujfB0&usqp=CAU',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRrv4O1FJ9r4GpmVbItcu_B1W3B7iIIc26UkWHYOg6_7I3WgcqYeNeeWGFyXrzHTVVo6rI&usqp=CAU',
    'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQWs3bi_57niGi73w0TNk0D-uVv5CZHms9E_UQEkgUk6wUWVqvMOGpfiki7HkZ3zyUema4&usqp=CAU',
  ];

  final ImagePicker _picker = ImagePicker();

  Future<void> _trocarFoto(int index) async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        maisFotosLinks[index] = File(pickedFile.path);
      });
    }
  }

  void _mostrarMaisFotosEditar(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Mais Fotos',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.vermelhoClaro,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  itemCount: maisFotosLinks.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemBuilder: (context, index) {
                    final foto = maisFotosLinks[index];
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: foto is String
                              ? Image.network(
                                  foto,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                )
                              : Image.file(
                                  foto,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => _trocarFoto(index),
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.laranjaClaro,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.all(6),
                              child: const Icon(
                                Icons.edit,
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
                const SizedBox(height: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.verdeClaro,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Fechar', style: TextStyle(fontFamily: 'Poppins')),
                ),
              ],
            ),
          ),
        );
      },
    );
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 25),
              Stack(
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.cinzaEscuro3),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ),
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

                Container(
                  padding: const EdgeInsets.all(16),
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
                      // Imagem principal com botão de editar para trocar foto 0
                      Center(
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color.fromARGB(255, 79, 79, 79).withOpacity(0.50),
                                    blurRadius: 0,
                                    offset: const Offset(6, 6),
                                  ),
                                ],
                                borderRadius: BorderRadius.circular(8), // Mantém o arredondado para combinar
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: maisFotosLinks.isNotEmpty
                                    ? (maisFotosLinks[0] is String
                                        ? Image.network(
                                            maisFotosLinks[0],
                                            height: 200,
                                            width: 200,
                                            fit: BoxFit.cover,
                                          )
                                        : Image.file(
                                            maisFotosLinks[0],
                                            height: 200,
                                            width: 200,
                                            fit: BoxFit.cover,
                                          ))
                                    : Container(
                                        height: 200,
                                        width: 200,
                                        color: Colors.grey[300],
                                        child: const Icon(Icons.image_not_supported, size: 50),
                                      ),
                              ),
                            ),
                            Positioned(
                              top: -8,
                              left: -8,
                              child: GestureDetector(
                                onTap: () => _trocarFoto(0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.laranjaClaro,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: const EdgeInsets.all(6),
                                  child: const Icon(Icons.edit, size: 20, color: Colors.white),
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 8,
                              left: 8,
                              child: GestureDetector(
                                onTap: () => _mostrarMaisFotosEditar(context),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '+${maisFotosLinks.length - 1} fotos',
                                    style: const TextStyle(
                                      fontFamily: 'Poppins',
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),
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
                        style: const TextStyle(
                          color: AppColors.cinzaClaro,
                          fontSize: 16,
                          fontFamily: 'Poppins',
                        ),
                        decoration: InputDecoration(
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
                        cursorColor: AppColors.cinzaEscuro,
                      ),

                      const SizedBox(height: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Categoria(s) do brinquedo',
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
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Container(
                                              padding: const EdgeInsets.all(20),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(20),
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                children: [
                                                  const Text(
                                                    'Atenção!',
                                                    style: TextStyle(
                                                      fontFamily: 'Poppins',
                                                      fontSize: 20,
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
                                                      fontSize: 18,
                                                      color: AppColors.cinzaEscuro,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 20),
                                                  SizedBox(
                                                    width: double.infinity,
                                                    child: ElevatedButton(
                                                      style: ElevatedButton.styleFrom(
                                                        backgroundColor: AppColors.verdeClaro,
                                                        shape: RoundedRectangleBorder(
                                                          borderRadius: BorderRadius.circular(12),
                                                        ),
                                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                                      ),
                                                      onPressed: () {
                                                        Navigator.of(context).pop();
                                                      },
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
                     
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 180,
                  child: ElevatedButton(
                    onPressed: () {
                      // ação para alterar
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
                      'ALTERAR',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                        fontSize: 20,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
             ],
          ),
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