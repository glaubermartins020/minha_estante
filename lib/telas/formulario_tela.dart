import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../modelos/livro.dart';
import '../viewmodels/estante_view_model.dart';

class FormularioTela extends StatefulWidget {
  final Livro? livroExistente;

  const FormularioTela({super.key, this.livroExistente});

  @override
  State<FormularioTela> createState() => _FormularioTelaState();
}

class _FormularioTelaState extends State<FormularioTela> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tituloController;
  late final TextEditingController _autorController;
  late String _statusLeitura;

  static const List<String> _statusOpcoes = [
    'Quero ler',
    'Lendo',
    'Lido',
  ];

  @override
  void initState() {
    super.initState();
    final livro = widget.livroExistente;
    _tituloController = TextEditingController(text: livro?.titulo ?? '');
    _autorController = TextEditingController(text: livro?.autor ?? '');
    _statusLeitura = _statusOpcoes.contains(livro?.statusLeitura)
        ? livro!.statusLeitura
        : 'Quero ler';
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _autorController.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = context.read<EstanteViewModel>();
    final ok = await vm.salvarLivro(
      livroExistente: widget.livroExistente,
      titulo: _tituloController.text,
      autor: _autorController.text,
      statusLeitura: _statusLeitura,
    );
    if (ok && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<EstanteViewModel>();
    final editando = widget.livroExistente != null;
    final caminhoFoto = vm.caminhoImagemSelecionada;

    return Scaffold(
      appBar: AppBar(
        title: Text(editando ? 'Editar livro' : 'Novo livro'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(labelText: 'Título'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Informe o título do livro'
                    : null,
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: vm.processandoAcao
                    ? null
                    : () => vm.pesquisarSugestoes(_tituloController.text),
                icon: const Icon(Icons.search),
                label: const Text('Buscar sugestões online'),
              ),
              if (vm.erroApi != null) ...[
                const SizedBox(height: 8),
                Text(
                  vm.erroApi!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              if (vm.sugestoesApi.isNotEmpty) ...[
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: vm.sugestoesApi.map((sugestao) {
                      return ListTile(
                        dense: true,
                        title: Text(sugestao.titulo),
                        subtitle: Text(sugestao.autor),
                        onTap: () {
                          _tituloController.text = sugestao.titulo;
                          _autorController.text = sugestao.autor;
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _autorController,
                decoration: const InputDecoration(labelText: 'Autor'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Informe o autor' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _statusLeitura,
                decoration:
                    const InputDecoration(labelText: 'Status de leitura'),
                items: _statusOpcoes
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (valor) {
                  if (valor != null) {
                    setState(() => _statusLeitura = valor);
                  }
                },
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: vm.processandoAcao
                        ? null
                        : () => vm.selecionarFoto(origem: ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galeria'),
                  ),
                  OutlinedButton.icon(
                    onPressed: vm.processandoAcao
                        ? null
                        : () => vm.selecionarFoto(origem: ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Câmera'),
                  ),
                  TextButton(
                    onPressed:
                        vm.processandoAcao ? null : () => vm.salvarSemFoto(),
                    child: const Text('Salvar sem foto'),
                  ),
                ],
              ),
              if (caminhoFoto != null && caminhoFoto.isNotEmpty) ...[
                const SizedBox(height: 12),
                SizedBox(
                  height: 160,
                  child: Image.file(
                    File(caminhoFoto),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Text('Pré-visualização indisponível'),
                    ),
                  ),
                ),
              ],
              if (vm.avisoImagem != null) ...[
                const SizedBox(height: 8),
                Text(
                  vm.avisoImagem!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (vm.mensagemErro != null) ...[
                const SizedBox(height: 12),
                Text(
                  vm.mensagemErro!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: vm.processandoAcao ? null : _salvar,
                child: vm.processandoAcao
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(editando ? 'Guardar alterações' : 'Guardar livro'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
