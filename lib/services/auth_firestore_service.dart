import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../modelos/livro.dart';

class AuthFirestoreException implements Exception {
  final String mensagem;
  const AuthFirestoreException(this.mensagem);

  @override
  String toString() => mensagem;
}

class AuthFirestoreService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  static const String _colecaoLivros = 'livros';

  AuthFirestoreService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  User? get usuarioAtual => _auth.currentUser;
  Stream<User?> get estadoSessao => _auth.authStateChanges();

  String _exigirUid() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.isEmpty) {
      throw const AuthFirestoreException(
          'Sessao expirada ou utilizador nao autenticado.');
    }
    return uid;
  }

  Future<User?> entrarComEmailSenha({
    required String email,
    required String senha,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );
      return cred.user;
    } on FirebaseAuthException catch (e) {
      throw AuthFirestoreException(e.message ?? 'Falha ao iniciar sessao.');
    } catch (_) {
      throw const AuthFirestoreException('Erro inesperado ao autenticar.');
    }
  }

  Future<User?> cadastrarComEmailSenha({
    required String email,
    required String senha,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: senha,
      );
      return cred.user;
    } on FirebaseAuthException catch (e) {
      throw AuthFirestoreException(e.message ?? 'Falha ao criar conta.');
    } catch (_) {
      throw const AuthFirestoreException('Erro inesperado ao registar conta.');
    }
  }

  Future<void> terminarSessao() async {
    await _auth.signOut();
  }

  Future<List<Livro>> listarLivrosDoUsuario() async {
    final uid = _exigirUid();
    try {
      final snapshot = await _firestore
          .collection(_colecaoLivros)
          .where('ownerId', isEqualTo: uid)
          .get();

      return snapshot.docs
          .map((doc) =>
              Livro.fromMap(doc.id, doc.data(), origem: OrigemDado.remoto))
          .toList();
    } on FirebaseException catch (e) {
      throw AuthFirestoreException(
          e.message ?? 'Falha ao consultar livros na nuvem.');
    } catch (_) {
      throw const AuthFirestoreException(
          'Erro inesperado ao consultar livros.');
    }
  }

  Future<String> criarLivro({
    required String titulo,
    required String autor,
    required String statusLeitura,
    String? caminhoImagem,
  }) async {
    final uid = _exigirUid();
    try {
      final docRef = await _firestore.collection(_colecaoLivros).add({
        'ownerId': uid,
        'titulo': titulo.trim(),
        'autor': autor.trim(),
        'statusLeitura': statusLeitura.trim(),
        'caminhoImagem': caminhoImagem,
        'criadoEm': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } on FirebaseException catch (e) {
      throw AuthFirestoreException(e.message ?? 'Falha ao criar livro.');
    } catch (_) {
      throw const AuthFirestoreException('Erro inesperado ao criar livro.');
    }
  }

  Future<void> atualizarLivro(Livro livro) async {
    final uid = _exigirUid();
    if (livro.id.isEmpty) {
      throw const AuthFirestoreException(
          'Identificador do livro invalido para atualizacao.');
    }
    try {
      await _firestore.collection(_colecaoLivros).doc(livro.id).update({
        'ownerId': uid,
        'titulo': livro.titulo.trim(),
        'autor': livro.autor.trim(),
        'statusLeitura': livro.statusLeitura.trim(),
        'caminhoImagem': livro.caminhoImagem,
        'atualizadoEm': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw AuthFirestoreException(e.message ?? 'Falha ao atualizar livro.');
    } catch (_) {
      throw const AuthFirestoreException('Erro inesperado ao atualizar livro.');
    }
  }

  Future<void> removerLivro(String livroId) async {
    _exigirUid();
    if (livroId.isEmpty) {
      throw const AuthFirestoreException(
          'Identificador do livro invalido para remocao.');
    }
    try {
      await _firestore.collection(_colecaoLivros).doc(livroId).delete();
    } on FirebaseException catch (e) {
      throw AuthFirestoreException(e.message ?? 'Falha ao remover livro.');
    } catch (_) {
      throw const AuthFirestoreException('Erro inesperado ao remover livro.');
    }
  }
}
