import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../modelos/livro.dart';

class CacheSnapshot {
  final List<Livro> livros;
  final DateTime? salvoEm;

  const CacheSnapshot({
    required this.livros,
    required this.salvoEm,
  });

  bool get temDados => livros.isNotEmpty;
}

class EstanteCacheService {
  static const String _prefixoItens = 'cache_estante_itens_';
  static const String _prefixoData = 'cache_estante_data_';

  String _chaveItens(String uid) => '$_prefixoItens$uid';
  String _chaveData(String uid) => '$_prefixoData$uid';

  Future<void> salvarCache(String uid, List<Livro> livros) async {
    final prefs = await SharedPreferences.getInstance();
    final agora = DateTime.now();
    final listaJson = livros
        .map(
          (l) => {
            'id': l.id,
            'ownerId': uid,
            'titulo': l.titulo,
            'autor': l.autor,
            'statusLeitura': l.statusLeitura,
            'caminhoImagem': l.caminhoImagem,
          },
        )
        .toList();

    await prefs.setString(_chaveItens(uid), jsonEncode(listaJson));
    await prefs.setString(_chaveData(uid), agora.toIso8601String());
  }

  Future<CacheSnapshot> lerCache(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final rawItens = prefs.getString(_chaveItens(uid));
    final rawData = prefs.getString(_chaveData(uid));

    if (rawItens == null || rawItens.isEmpty) {
      return const CacheSnapshot(livros: [], salvoEm: null);
    }

    final decoded = jsonDecode(rawItens);
    if (decoded is! List) {
      return const CacheSnapshot(livros: [], salvoEm: null);
    }

    final livros = decoded
        .whereType()
        .map((item) => Livro.fromMap(
              (item['id'] ?? '').toString(),
              Map<String, dynamic>.from(item),
              origem: OrigemDado.cache,
            ))
        .toList();

    final salvoEm = rawData != null ? DateTime.tryParse(rawData) : null;
    return CacheSnapshot(livros: livros, salvoEm: salvoEm);
  }

  Future<void> limparCacheUsuario(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chaveItens(uid));
    await prefs.remove(_chaveData(uid));
  }
}
