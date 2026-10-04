import 'package:flutter/material.dart';

import 'estado/catalogo.dart';
import 'telas/lista_tela.dart';
import 'tema.dart';

class EstanteApp extends StatefulWidget {
  const EstanteApp({super.key, this.catalogo});

  /// Permite injetar um catálogo já preenchido (usado nos testes).
  final Catalogo? catalogo;

  @override
  State<EstanteApp> createState() => _EstanteAppState();
}

class _EstanteAppState extends State<EstanteApp> {
  late final Catalogo _catalogo = widget.catalogo ?? Catalogo();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Minha Estante',
      debugShowCheckedModeBanner: false,
      theme: temaClaro(),
      darkTheme: temaEscuro(),
      home: ListaTela(catalogo: _catalogo),
    );
  }
}
