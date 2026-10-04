import 'package:flutter/foundation.dart';

import '../modelos/livro.dart';

/// Guarda a coleção de livros em memória e avisa as telas quando muda.
class Catalogo extends ChangeNotifier {
  Catalogo([Iterable<Livro> iniciais = const []]) : _livros = [...iniciais];

  final List<Livro> _livros;
  int _contador = 0;

  List<Livro> get livros => List.unmodifiable(_livros);

  bool get vazio => _livros.isEmpty;

  Livro? porId(String id) {
    for (final livro in _livros) {
      if (livro.id == id) return livro;
    }
    return null;
  }

  Livro adicionar({
    required String titulo,
    required String autor,
    required String genero,
    required int nota,
    required bool lido,
    String anotacoes = '',
  }) {
    _contador++;
    final livro = Livro(
      id: 'livro-$_contador',
      titulo: titulo,
      autor: autor,
      genero: genero,
      nota: nota,
      lido: lido,
      anotacoes: anotacoes,
    );
    _livros.add(livro);
    notifyListeners();
    return livro;
  }

  void atualizar(Livro editado) {
    final posicao = _livros.indexWhere((l) => l.id == editado.id);
    if (posicao < 0) return;
    _livros[posicao] = editado;
    notifyListeners();
  }
}
