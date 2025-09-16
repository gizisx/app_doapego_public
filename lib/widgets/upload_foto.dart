import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UploadFotoPage extends StatefulWidget {
  const UploadFotoPage({super.key});

  @override
  State<UploadFotoPage> createState() => _UploadFotoPageState();
}

class _UploadFotoPageState extends State<UploadFotoPage> {
  File? imagem;
  String? imageUrl;

  Future<void> escolherFoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        imagem = File(picked.path);
      });
    }
  }

  Future<void> uploadFoto() async {
    if (imagem == null) return;

    final fileName = DateTime.now().toIso8601String() + ".jpg";

    try {
      // Upload para o bucket "doacoes"
      await Supabase.instance.client.storage
          .from('doacoes')
          .upload(fileName, imagem!);

      // URL pública da foto
      final url = Supabase.instance.client.storage
          .from('doacoes')
          .getPublicUrl(fileName);

      setState(() {
        imageUrl = url;
      });

      print('Foto enviada com sucesso: $url');
    } catch (e) {
      print('Erro ao enviar: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload de Foto')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            imagem != null
                ? Image.file(imagem!, width: 200)
                : const Text('Nenhuma imagem selecionada'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: escolherFoto,
              child: const Text('Escolher Foto'),
            ),
            ElevatedButton(
              onPressed: uploadFoto,
              child: const Text('Enviar para Supabase'),
            ),
            if (imageUrl != null) ...[
              const SizedBox(height: 20),
              Image.network(imageUrl!, width: 200),
            ],
          ],
        ),
      ),
    );
  }
}
