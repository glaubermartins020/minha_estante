import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../modelos/livro.dart';
import '../viewmodels/estante_view_model.dart';
import 'detalhe_tela.dart';
import 'formulario_tela.dart';

class ListaTela extends StatefulWidget {
  const ListaTela({super.key});

  @override
  State<ListaTela> createState() => _ListaTelaState();
}

class _ListaTelaState extends State<ListaTela> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<EstanteViewModel>().carregarEstante();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EstanteViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha Estante'),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            onPressed: vm.processandoAcao ? null : () => vm.carregarEstante(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Sair',
            onPressed: vm.processandoAcao ? null : () => vm.sair(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          if (vm.emModoCache && vm.rotuloCache != null)
            Container(
              width: double.infinity,
              color: Theme.of(context).colorScheme.secondaryContainer,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                'Modo offline — ${vm.rotuloCache}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          Expanded(child: _construirCorpo(context, vm)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Adicionar livro',
        onPressed: () {
          vm.prepararFormulario();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const FormularioTela()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _construirCorpo(BuildContext context, EstanteViewModel vm) {
    switch (vm.estado) {
      case EstadoEstante.carregando:
        return const Center(child: CircularProgressIndicator());

      case EstadoEstante.erro:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  vm.mensagemErro ?? 'Ocorreu um erro ao carregar os livros.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                if (vm.podeTentarNovamente)
                  ElevatedButton.icon(
                    onPressed: () => vm.tentarNovamente(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tentar novamente'),
                  ),
              ],
            ),
          ),
        );

      case EstadoEstante.vazio:
        return const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'A sua estante ainda está vazia. Toque em + para adicionar um livro.',
              textAlign: TextAlign.center,
            ),
          ),
        );

      case EstadoEstante.sucesso:
        return RefreshIndicator(
          onRefresh: () => vm.carregarEstante(),
          child: ListView.separated(
            itemCount: vm.livros.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final Livro livro = vm.livros[index];
              return ListTile(
                leading: const Icon(Icons.menu_book),
                title: Text(livro.titulo),
                subtitle: Text('${livro.autor} • ${livro.statusLeitura}'),
                trailing: livro.origem == OrigemDado.cache
                    ? const Chip(label: Text('Cache'))
                    : const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => DetalheTela(livro: livro),
                    ),
                  );
                },
              );
            },
          ),
        );
    }
  }
}
