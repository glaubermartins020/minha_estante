import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'repositories/estante_repository.dart';
import 'services/auth_firestore_service.dart';
import 'services/estante_cache_service.dart';
import 'services/imagem_service.dart';
import 'services/livro_api_service.dart';
import 'viewmodels/estante_view_model.dart';

const FirebaseOptions _webFirebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyD04FjlyJTfVqFxAD_NVNkuOjDY6BVfT_4',
  appId: '1:647362452578:web:b593a0236db9f95fb7453b',
  messagingSenderId: '647362452578',
  projectId: 'minha-estante-app-8636e',
  storageBucket: 'minha-estante-app-8636e.firebasestorage.app',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    await Firebase.initializeApp(options: _webFirebaseOptions);
  } else {
    await Firebase.initializeApp();
  }

  runApp(
    ChangeNotifierProvider<EstanteViewModel>(
      create: (_) => EstanteViewModel(
        EstanteRepository(
          api: LivroApiService(),
          authFirestore: AuthFirestoreService(),
          cache: EstanteCacheService(),
          imagem: ImagemService(),
        ),
      ),
      child: const MinhaEstanteApp(),
    ),
  );
}
