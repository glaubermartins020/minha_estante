import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../modelos/livro.dart';
import '../repositories/estante_repository.dart';
import '../services/imagem_service.dart';
import '../services/livro_api_service.dart';

enum EstadoEstante {
  carregando,
  sucesso,
  vazio,
  erro,
}

class EstanteViewModel extends ChangeNotifier {
  final EstanteRepository _repository;

  EstanteViewModel(this._repository);

  EstadoEstante _estado = EstadoEstante.carregando;
  List<Livro> _livros = const [];
  String? _mensagemErro;
  bool _podeTentarNovamente = true;
  bool _emModoCache = false;
  DateTime? _cacheAtualizadoEm;
  bool _processandoAcao = false;
  List<SugestaoLivroApi> _sugestoesApi = const [];
  String? _erroApi;
  String? _caminhoImagemSelecionada;
  String? _avisoImagem;
  int _requisicaoBuscaSeq = 0;
  Future<void> Function()? _ultimaAcaoRecuperavel;

  EstadoEstante get estado => _estado;
  List<Livro> get livros => _livros;
  String? get mensagemErro => _mensagemErro;
  bool get podeTentarNovamente => _podeTentarNovamente;
  bool get emModoCache => _emModoCache;
  DateTime? get cacheAtualizadoEm => _cacheAtualizadoEm;
  bool get processandoAcao => _processandoAcao;
  List<SugestaoLivroApi> get sugestoesApi => _sugestoesApi;
  String? get erroApi => _erroApi;
  String? get caminhoImagemSelecionada => _caminhoImagemSelecionada;
  String? get avisoImagem => _avisoImagem;

  String? get rotuloCache {
    if (!_emModoCache) return null;
    final data = _cacheAtualizadoEm;
    if (data == null) return 'Dados salvos no cache local';
    final hora = data.hour.toString().padLeft(2, '0');
    final minuto = data.minute.toString().padLeft(2, '0');
    return 'Dados salvos às $hora:$minuto';
  }

  Future<void> carregarEstante() async {
    _ultimaAcaoRecuperavel = carregarEstante;
    _estado = EstadoEstante.carregando;
    _mensagemErro = null;
    notifyListeners();

    try {
      final resultado = await _repository.carregarEstante();
      _livros = resultado.livros;
      _emModoCache = resultado.veioDoCache;
      _cacheAtualizadoEm = resultado.atualizadoEm;
      _estado = _livros.isEmpty ? EstadoEstante.vazio : EstadoEstante.sucesso;
    } on FalhaRepositorio catch (e) {
      _mensagemErro = e.mensagem;
      _podeTentarNovamente = e.recuperavel;
      _estado = EstadoEstante.erro;
    } catch (_) {
      _mensagemErro = 'Falha inesperada ao carregar a estante.';
      _podeTentarNovamente = true;
      _estado = EstadoEstante.erro;
    }
    notifyListeners();
  }

  Future<void> tentarNovamente() async {
    final acao = _ultimaAcaoRecuperavel;
    if (acao != null) {
      await acao();
    } else {
      await carregarEstante();
    }
  }

  Future<bool> salvarLivro({
    Livro? livroExistente,
    required String titulo,
    required String autor,
    required String statusLeitura,
  }) async {
    _processandoAcao = true;
    _mensagemErro = null;
    notifyListeners();

    try {
      if (livroExistente == null) {
        await _repository.adicionarLivro(
          titulo: titulo,
          autor: autor,
          statusLeitura: statusLeitura,
          caminhoImagem: _caminhoImagemSelecionada,
        );
      } else {
        await _repository.editarLivro(
          livroExistente.copyWith(
            titulo: titulo,
            autor: autor,
            statusLeitura: statusLeitura,
            caminhoImagem:
                _caminhoImagemSelecionada ?? livroExistente.caminhoImagem,
          ),
        );
      }
      _caminhoImagemSelecionada = null;
      _avisoImagem = null;
      final resultado = await _repository.carregarEstante();
      _livros = resultado.livros;
      _emModoCache = resultado.veioDoCache;
      _cacheAtualizadoEm = resultado.atualizadoEm;
      _estado = _livros.isEmpty ? EstadoEstante.vazio : EstadoEstante.sucesso;
      _processandoAcao = false;
      notifyListeners();
      return true;
    } on FalhaRepositorio catch (e) {
      _mensagemErro = e.mensagem;
      _podeTentarNovamente = e.recuperavel;
      _processandoAcao = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> removerLivro(String id) async {
    _processandoAcao = true;
    notifyListeners();
    try {
      await _repository.excluirLivro(id);
      final resultado = await _repository.carregarEstante();
      _livros = resultado.livros;
      _emModoCache = resultado.veioDoCache;
      _cacheAtualizadoEm = resultado.atualizadoEm;
      _estado = _livros.isEmpty ? EstadoEstante.vazio : EstadoEstante.sucesso;
      _processandoAcao = false;
      notifyListeners();
      return true;
    } on FalhaRepositorio catch (e) {
      _mensagemErro = e.mensagem;
      _podeTentarNovamente = e.recuperavel;
      _processandoAcao = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> pesquisarSugestoes(String consulta) async {
    final seqAtual = ++_requisicaoBuscaSeq;
    _erroApi = null;

    if (consulta.trim().isEmpty) {
      _sugestoesApi = const [];
      notifyListeners();
      return;
    }

    try {
      final itens = await _repository.pesquisarNaApi(consulta);
      if (seqAtual != _requisicaoBuscaSeq) return;
      _sugestoesApi = itens;
      notifyListeners();
    } on FalhaRepositorio catch (e) {
      if (seqAtual != _requisicaoBuscaSeq) return;
      _erroApi = e.mensagem;
      notifyListeners();
    }
  }

  Future<void> selecionarFoto(
      {ImageSource origem = ImageSource.gallery}) async {
    final resposta = await _repository.selecionarFoto(origem: origem);
    if (resposta.status == ResultadoSelecaoImagem.selecionada) {
      _caminhoImagemSelecionada = resposta.caminhoArquivo;
      _avisoImagem = null;
    } else {
      _avisoImagem = resposta.mensagem;
    }
    notifyListeners();
  }

  void salvarSemFoto() {
    _caminhoImagemSelecionada = null;
    _avisoImagem = 'Optou por salvar sem foto.';
    notifyListeners();
  }

  void prepararFormulario({Livro? livro}) {
    _caminhoImagemSelecionada = livro?.caminhoImagem;
    _avisoImagem = null;
    _sugestoesApi = const [];
    _erroApi = null;
    notifyListeners();
  }

  Future<void> entrar({required String email, required String senha}) async {
    _processandoAcao = true;
    _mensagemErro = null;
    notifyListeners();
    try {
      await _repository.entrar(email: email, senha: senha);
      await carregarEstante();
    } on FalhaRepositorio catch (e) {
      _mensagemErro = e.mensagem;
      _estado = EstadoEstante.erro;
    } finally {
      _processandoAcao = false;
      notifyListeners();
    }
  }

  Future<void> cadastrar({required String email, required String senha}) async {
    _processandoAcao = true;
    _mensagemErro = null;
    notifyListeners();
    try {
      await _repository.cadastrar(email: email, senha: senha);
      await carregarEstante();
    } on FalhaRepositorio catch (e) {
      _mensagemErro = e.mensagem;
      _estado = EstadoEstante.erro;
    } finally {
      _processandoAcao = false;
      notifyListeners();
    }
  }

  Future<void> sair() async {
    await _repository.sair();
    _livros = const [];
    _emModoCache = false;
    _cacheAtualizadoEm = null;
    notifyListeners();
  }
}
