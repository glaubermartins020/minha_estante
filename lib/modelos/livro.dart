class Livro {
  const Livro({
    required this.id,
    required this.titulo,
    required this.autor,
    required this.genero,
    required this.nota,
    this.lido = false,
    this.anotacoes = '',
  });

  final String id;
  final String titulo;
  final String autor;
  final String genero;
  final int nota;
  final bool lido;
  final String anotacoes;

  Livro copyWith({
    String? titulo,
    String? autor,
    String? genero,
    int? nota,
    bool? lido,
    String? anotacoes,
  }) {
    return Livro(
      id: id,
      titulo: titulo ?? this.titulo,
      autor: autor ?? this.autor,
      genero: genero ?? this.genero,
      nota: nota ?? this.nota,
      lido: lido ?? this.lido,
      anotacoes: anotacoes ?? this.anotacoes,
    );
  }
}
