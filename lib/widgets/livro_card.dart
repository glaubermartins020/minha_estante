import 'package:flutter/material.dart';

import '../modelos/livro.dart';

/// Item da lista. Extraído para não repetir o layout do cartão e para
/// concentrar o texto lido pelos leitores de tela.
class LivroCard extends StatelessWidget {
  const LivroCard({super.key, required this.livro, required this.aoTocar});

  final Livro livro;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final inicial = livro.titulo.trim().isEmpty
        ? '?'
        : livro.titulo.trim()[0].toUpperCase();

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        minVerticalPadding: 12,
        onTap: aoTocar,
        leading: ExcludeSemantics(
          child: CircleAvatar(
            backgroundColor: esquema.primaryContainer,
            foregroundColor: esquema.onPrimaryContainer,
            child: Text(inicial),
          ),
        ),
        title: Text(livro.titulo, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${livro.autor} · ${livro.genero}${livro.lido ? ' · Lido' : ''}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Semantics(
          label: 'Nota ${livro.nota} de 5',
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.star, size: 20, color: esquema.primary),
              const SizedBox(width: 4),
              Text('${livro.nota}'),
            ],
          ),
        ),
      ),
    );
  }
}
