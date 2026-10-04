import 'package:flutter/material.dart';

import '../estado/catalogo.dart';
import '../widgets/estado_vazio.dart';
import '../widgets/livro_card.dart';
import 'detalhe_tela.dart';
import 'formulario_tela.dart';

class ListaTela extends StatelessWidget {
  const ListaTela({super.key, required this.catalogo});

  final Catalogo catalogo;

  Future<void> _novo(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final salvo = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => FormularioTela(catalogo: catalogo)),
    );
    if (salvo == true) {
      messenger.showSnackBar(const SnackBar(content: Text('Livro adicionado')));
    }
  }

  void _abrir(BuildContext context, String id) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetalheTela(catalogo: catalogo, livroId: id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: catalogo,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Minha Estante')),
          body: catalogo.vazio
              ? EstadoVazio(aoAdicionar: () => _novo(context))
              : _Colecao(
                  catalogo: catalogo,
                  aoAbrir: (id) => _abrir(context, id),
                ),
          floatingActionButton: catalogo.vazio
              ? null
              : FloatingActionButton.extended(
                  key: const Key('botao-novo'),
                  onPressed: () => _novo(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Novo livro'),
                ),
        );
      },
    );
  }
}

class _Colecao extends StatelessWidget {
  const _Colecao({required this.catalogo, required this.aoAbrir});

  final Catalogo catalogo;
  final void Function(String id) aoAbrir;

  @override
  Widget build(BuildContext context) {
    final livros = catalogo.livros;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          itemCount: livros.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, i) => LivroCard(
            livro: livros[i],
            aoTocar: () => aoAbrir(livros[i].id),
          ),
        ),
      ),
    );
  }
}
