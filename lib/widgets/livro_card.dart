import 'dart:io';
import 'package:flutter/material.dart';
import '../modelos/livro.dart';

class LivroCard extends StatelessWidget {
  final Livro livro;
  final VoidCallback? onTap;

  const LivroCard({
    super.key,
    required this.livro,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final temFoto =
        livro.caminhoImagem != null && livro.caminhoImagem!.isNotEmpty;

    return Card(
      child: ListTile(
        leading: temFoto
            ? ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.file(
                  File(livro.caminhoImagem!),
                  width: 48,
                  height: 64,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.menu_book),
                ),
              )
            : const Icon(Icons.menu_book),
        title: Text(livro.titulo),
        subtitle: Text('${livro.autor} • ${livro.statusLeitura}'),
        trailing: livro.origem == OrigemDado.cache
            ? const Chip(label: Text('Cache'))
            : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
