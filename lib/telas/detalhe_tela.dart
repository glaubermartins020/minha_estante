import 'package:flutter/material.dart';

import '../estado/catalogo.dart';
import '../modelos/livro.dart';
import 'formulario_tela.dart';

class DetalheTela extends StatelessWidget {
  const DetalheTela({
    super.key,
    required this.catalogo,
    required this.livroId,
  });

  final Catalogo catalogo;
  final String livroId;

  Future<void> _editar(BuildContext context, Livro livro) async {
    final messenger = ScaffoldMessenger.of(context);
    final salvo = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => FormularioTela(catalogo: catalogo, livro: livro),
      ),
    );
    if (salvo == true) {
      messenger.showSnackBar(const SnackBar(content: Text('Livro atualizado')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: catalogo,
      builder: (context, _) {
        final livro = catalogo.porId(livroId);
        if (livro == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Livro não encontrado')),
          );
        }
        final tema = Theme.of(context);
        return Scaffold(
          appBar: AppBar(
            title: const Text('Detalhes'),
            actions: [
              IconButton(
                tooltip: 'Editar livro',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _editar(context, livro),
              ),
            ],
          ),
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(livro.titulo, style: tema.textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text(livro.autor, style: tema.textTheme.titleMedium),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(label: Text(livro.genero)),
                        Chip(label: Text(livro.lido ? 'Lido' : 'Não lido')),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _Estrelas(nota: livro.nota),
                    const SizedBox(height: 24),
                    Text('Anotações', style: tema.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      livro.anotacoes.isEmpty
                          ? 'Nenhuma anotação.'
                          : livro.anotacoes,
                      style: tema.textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Estrelas extends StatelessWidget {
  const _Estrelas({required this.nota});

  final int nota;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return Semantics(
      label: 'Nota $nota de 5',
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(i <= nota ? Icons.star : Icons.star_border, color: cor),
        ],
      ),
    );
  }
}
