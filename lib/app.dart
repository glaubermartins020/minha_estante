import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'repositories/estante_repository.dart';
import 'services/auth_firestore_service.dart';
import 'services/estante_cache_service.dart';
import 'services/imagem_service.dart';
import 'services/livro_api_service.dart';
import 'telas/lista_tela.dart';
import 'telas/login_tela.dart';
import 'viewmodels/estante_view_model.dart';

class MinhaEstanteApp extends StatefulWidget {
  const MinhaEstanteApp({super.key});

  @override
  State<MinhaEstanteApp> createState() => _MinhaEstanteAppState();
}

class _MinhaEstanteAppState extends State<MinhaEstanteApp> {
  late final AuthFirestoreService _authFirestore;
  late final EstanteRepository _repository;

  @override
  void initState() {
    super.initState();
    _authFirestore = AuthFirestoreService();
    _repository = EstanteRepository(
      authFirestore: _authFirestore,
      cache: EstanteCacheService(),
      api: LivroApiService(),
      imagem: ImagemService(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<EstanteViewModel>(
      create: (_) => EstanteViewModel(_repository),
      child: MaterialApp(
        title: 'Minha Estante',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.indigo,
        ),
        home: StreamBuilder<User?>(
          stream: _authFirestore.estadoSessao,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.data == null) {
              return const LoginTela();
            }
            return const ListaTela();
          },
        ),
      ),
    );
  }
}
