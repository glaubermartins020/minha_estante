import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class LivroApiException implements Exception {
  final String mensagem;
  const LivroApiException(this.mensagem);

  @override
  String toString() => mensagem;
}

class SugestaoLivroApi {
  final String titulo;
  final String autor;

  const SugestaoLivroApi({
    required this.titulo,
    required this.autor,
  });
}

class LivroApiService {
  final http.Client _client;
  final Duration timeout;

  LivroApiService({
    http.Client? client,
    this.timeout = const Duration(seconds: 8),
  }) : _client = client ?? http.Client();

  Future<List<SugestaoLivroApi>> buscarLivrosPorTitulo(String consulta) async {
    final termo = consulta.trim();
    if (termo.isEmpty) {
      return const [];
    }

    final uri = Uri.https(
      'openlibrary.org',
      '/search.json',
      {'q': termo, 'limit': '5'},
    );

    try {
      final response = await _client.get(uri).timeout(timeout);

      if (response.statusCode != 200) {
        throw LivroApiException(
          'Servico de livros indisponivel no momento (HTTP ${response.statusCode}).',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map || decoded['docs'] is! List) {
        throw const LivroApiException(
            'Resposta invalida do servico de livros.');
      }

      final docs = decoded['docs'] as List;
      return docs.whereType().map((item) {
        final mapa = Map<String, dynamic>.from(item);
        final titulo = (mapa['title'] ?? 'Titulo nao informado').toString();
        final autores = mapa['author_name'];
        final autor = (autores is List && autores.isNotEmpty)
            ? autores.first.toString()
            : 'Autor nao informado';
        return SugestaoLivroApi(titulo: titulo, autor: autor);
      }).toList();
    } on TimeoutException {
      throw const LivroApiException(
          'Tempo esgotado ao consultar o servico de livros.');
    } on LivroApiException {
      rethrow;
    } catch (_) {
      throw const LivroApiException(
          'Falha ao conectar ou interpretar dados do servico de livros.');
    }
  }
}
