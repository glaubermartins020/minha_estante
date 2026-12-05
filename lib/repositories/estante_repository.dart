import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import '../modelos/livro.dart';
import '../services/auth_firestore_service.dart';
import '../services/estante_cache_service.dart';
import '../services/imagem_service.dart';
import '../services/livro_api_service.dart';

class FalhaRepositorio implements Exception {
  final String mensagem;
  final bool recuperavel;

  const FalhaRepositorio({
    required this.mensagem,
    this.recuperavel = true,
  });

  @override
  String toString() => mensagem;
}

class ResultadoEstante {
  final List<Livro> livros;
  final bool veioDoCache;
  final DateTime? atualizadoEm;

  const ResultadoEstante({
    required this.livros,
    this.veioDoCache = false,
    this.atualizadoEm,
  });
}

class EstanteRepository {
  final AuthFirestoreService _authFirestore;
  final EstanteCacheService _cache;
  final LivroApiService _api;
  final ImagemService _imagem;

  EstanteRepository({
    required AuthFirestoreService authFirestore,
    required EstanteCacheService cache,
    required LivroApiService api,
    required ImagemService imagem,
  })  : _authFirestore = authFirestore,
        _cache = cache,
        _api = api,
        _imagem = imagem;

  User? get usuarioAtual => _authFirestore.usuarioAtual;
  Stream<User?> get estadoSessao => _authFirestore.estadoSessao;

  Future<void> entrar({required String email, required String senha}) async {
    try {
      await _authFirestore.entrarComEmailSenha(email: email, senha: senha);
    } on AuthFirestoreException catch (e) {
      throw FalhaRepositorio(mensagem: e.mensagem);
    }
  }

  Future<void> cadastrar({required String email, required String senha}) async {
    try {
      await _authFirestore.cadastrarComEmailSenha(email: email, senha: senha);
    } on AuthFirestoreException catch (e) {
      throw FalhaRepositorio(mensagem: e.mensagem);
    }
  }

  Future<void> sair() async {
    final uid = _authFirestore.usuarioAtual?.uid;
    if (uid != null && uid.isNotEmpty) {
      await _cache.limparCacheUsuario(uid);
    }
    await _authFirestore.terminarSessao();
  }

  Future<ResultadoEstante> carregarEstante() async {
    final uid = _authFirestore.usuarioAtual?.uid;
    if (uid == null || uid.isEmpty) {
      throw const FalhaRepositorio(
        mensagem: 'Sessao expirada. Faca login novamente.',
        recuperavel: false,
      );
    }

    try {
      final livrosRemotos = await _authFirestore.listarLivrosDoUsuario();
      await _cache.salvarCache(uid, livrosRemotos);
      return ResultadoEstante(
        livros: livrosRemotos,
        veioDoCache: false,
        atualizadoEm: DateTime.now(),
      );
    } on AuthFirestoreException catch (e) {
      final snapshotCache = await _cache.lerCache(uid);
      if (snapshotCache.temDados) {
        return ResultadoEstante(
          livros: snapshotCache.livros,
          veioDoCache: true,
          atualizadoEm: snapshotCache.salvoEm,
        );
      }
      throw FalhaRepositorio(mensagem: e.mensagem);
    }
  }

  Future<void> adicionarLivro({
    required String titulo,
    required String autor,
    required String statusLeitura,
    String? caminhoImagem,
  }) async {
    final uid = _authFirestore.usuarioAtual?.uid;
    if (uid == null || uid.isEmpty) {
      throw const FalhaRepositorio(
        mensagem: 'Utilizador nao autenticado.',
        recuperavel: false,
      );
    }
    if (titulo.trim().isEmpty || autor.trim().isEmpty) {
      throw const FalhaRepositorio(
        mensagem: 'Preencha o titulo e o autor do livro.',
        recuperavel: true,
      );
    }

    try {
      await _authFirestore.criarLivro(
        titulo: titulo,
        autor: autor,
        statusLeitura: statusLeitura,
        caminhoImagem: caminhoImagem,
      );
      await carregarEstante();
    } on AuthFirestoreException catch (e) {
      throw FalhaRepositorio(mensagem: e.mensagem);
    }
  }

  Future<void> editarLivro(Livro livro) async {
    try {
      await _authFirestore.atualizarLivro(livro);
      await carregarEstante();
    } on AuthFirestoreException catch (e) {
      throw FalhaRepositorio(mensagem: e.mensagem);
    }
  }

  Future<void> excluirLivro(String livroId) async {
    try {
      await _authFirestore.removerLivro(livroId);
      await carregarEstante();
    } on AuthFirestoreException catch (e) {
      throw FalhaRepositorio(mensagem: e.mensagem);
    }
  }

  Future<List<SugestaoLivroApi>> pesquisarNaApi(String consulta) async {
    try {
      return await _api.buscarLivrosPorTitulo(consulta);
    } on LivroApiException catch (e) {
      throw FalhaRepositorio(mensagem: e.mensagem);
    }
  }

  Future<SelecaoImagemResposta> selecionarFoto({
    ImageSource origem = ImageSource.gallery,
  }) {
    return _imagem.escolherImagem(origem: origem);
  }
}
