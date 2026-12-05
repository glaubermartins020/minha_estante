enum OrigemDado {
  remoto,
  cache,
  local,
}

class Livro {
  final String id;
  final String ownerId;
  final String titulo;
  final String autor;
  final String statusLeitura;
  final String? caminhoImagem;
  final OrigemDado origem;

  const Livro({
    required this.id,
    required this.ownerId,
    required this.titulo,
    required this.autor,
    required this.statusLeitura,
    this.caminhoImagem,
    this.origem = OrigemDado.remoto,
  });

  Livro copyWith({
    String? id,
    String? ownerId,
    String? titulo,
    String? autor,
    String? statusLeitura,
    String? caminhoImagem,
    OrigemDado? origem,
  }) {
    return Livro(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      titulo: titulo ?? this.titulo,
      autor: autor ?? this.autor,
      statusLeitura: statusLeitura ?? this.statusLeitura,
      caminhoImagem: caminhoImagem ?? this.caminhoImagem,
      origem: origem ?? this.origem,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerId': ownerId,
      'titulo': titulo,
      'autor': autor,
      'statusLeitura': statusLeitura,
      'caminhoImagem': caminhoImagem,
    };
  }

  factory Livro.fromMap(String id, Map<String, dynamic> map,
      {OrigemDado origem = OrigemDado.remoto}) {
    return Livro(
      id: id,
      ownerId: (map['ownerId'] ?? '').toString(),
      titulo: (map['titulo'] ?? '').toString(),
      autor: (map['autor'] ?? '').toString(),
      statusLeitura: (map['statusLeitura'] ?? 'Quero ler').toString(),
      caminhoImagem: map['caminhoImagem'] as String?,
      origem: origem,
    );
  }
}
