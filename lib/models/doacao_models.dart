class Categoria {
  final int id;
  final String nome;

  Categoria({required this.id, required this.nome});
}

class Ong {
  final int id;
  final String nome;
  final String local;
  final String imagem;

  Ong({
    required this.id,
    required this.nome,
    required this.local,
    required this.imagem,
  });
}
