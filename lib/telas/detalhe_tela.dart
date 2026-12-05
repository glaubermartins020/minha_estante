import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modelos/livro.dart';
import '../viewmodels/estante_view_model.dart';
import 'formulario_tela.dart';

class DetalheTela extends StatelessWidget {
  final Livro livro;

  const DetalheTela({super.key, required this.livro});

  Future<void> _confirmarExclusao(BuildContext context) async {
    final vm = context.read<EstanteViewModel>();
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir livro'),
        content: Text('Deseja remover "${livro.titulo}" da estante?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar == true && context.mounted) {
      final ok = await vm.removerLivro(livro.id);
      if (ok && context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EstanteViewModel>();
    final temFoto =
        livro.caminhoImagem != null && livro.caminhoImagem!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(livro.titulo),
        actions: [
          IconButton(
            tooltip: 'Editar',
            onPressed: vm.processandoAcao
                ? null
                : () {
                    vm.prepararFormulario(livro: livro);
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => FormularioTela(livroExistente: livro),
                      ),
                    );
                  },
            icon: const Icon(Icons.edit),
          ),
          IconButton(
            tooltip: 'Excluir',
            onPressed:
                vm.processandoAcao ? null : () => _confirmarExclusao(context),
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (temFoto) ...[
              SizedBox(
                height: 200,
                width: double.infinity,
                child: Image.file(
                  File(livro.caminhoImagem!),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Text('Imagem indisponível neste dispositivo'),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              livro.titulo,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('Autor: ${livro.autor}'),
            const SizedBox(height: 4),
            Text('Status de leitura: ${livro.statusLeitura}'),
            const SizedBox(height: 4),
            Text('Origem: ${livro.origem.name}'),
            if (vm.mensagemErro != null) ...[
              const SizedBox(height: 16),
              Text(
                vm.mensagemErro!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
