import 'package:flutter/material.dart';

import '../estado/catalogo.dart';
import '../modelos/livro.dart';

/// Serve para cadastrar (livro == null) e para editar um livro existente.
class FormularioTela extends StatefulWidget {
  const FormularioTela({super.key, required this.catalogo, this.livro});

  final Catalogo catalogo;
  final Livro? livro;

  @override
  State<FormularioTela> createState() => _FormularioTelaState();
}

class _FormularioTelaState extends State<FormularioTela> {
  final _chave = GlobalKey<FormState>();
  late final TextEditingController _titulo;
  late final TextEditingController _autor;
  late final TextEditingController _genero;
  late final TextEditingController _anotacoes;
  late int _nota;
  late bool _lido;

  bool get _editando => widget.livro != null;

  @override
  void initState() {
    super.initState();
    final l = widget.livro;
    _titulo = TextEditingController(text: l?.titulo ?? '');
    _autor = TextEditingController(text: l?.autor ?? '');
    _genero = TextEditingController(text: l?.genero ?? '');
    _anotacoes = TextEditingController(text: l?.anotacoes ?? '');
    _nota = l?.nota ?? 3;
    _lido = l?.lido ?? false;
  }

  @override
  void dispose() {
    _titulo.dispose();
    _autor.dispose();
    _genero.dispose();
    _anotacoes.dispose();
    super.dispose();
  }

  String? _obrigatorio(String? valor, String campo, {int minimo = 1}) {
    final texto = valor?.trim() ?? '';
    if (texto.isEmpty) return 'Informe $campo';
    if (texto.length < minimo) {
      return 'Use pelo menos $minimo caracteres';
    }
    return null;
  }

  void _salvar() {
    if (!_chave.currentState!.validate()) return;

    final titulo = _titulo.text.trim();
    final autor = _autor.text.trim();
    final genero = _genero.text.trim();
    final anotacoes = _anotacoes.text.trim();

    if (_editando) {
      widget.catalogo.atualizar(
        widget.livro!.copyWith(
          titulo: titulo,
          autor: autor,
          genero: genero,
          nota: _nota,
          lido: _lido,
          anotacoes: anotacoes,
        ),
      );
    } else {
      widget.catalogo.adicionar(
        titulo: titulo,
        autor: autor,
        genero: genero,
        nota: _nota,
        lido: _lido,
        anotacoes: anotacoes,
      );
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar livro' : 'Novo livro')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _chave,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: const Key('campo-titulo'),
                    controller: _titulo,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Título'),
                    validator: (v) => _obrigatorio(v, 'o título', minimo: 2),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('campo-autor'),
                    controller: _autor,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Autor'),
                    validator: (v) => _obrigatorio(v, 'o autor'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    key: const Key('campo-genero'),
                    controller: _genero,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Gênero'),
                    validator: (v) => _obrigatorio(v, 'o gênero'),
                  ),
                  const SizedBox(height: 16),
                  Text('Nota', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [
                      for (var n = 1; n <= 5; n++)
                        ButtonSegment<int>(
                          value: n,
                          label: Text('$n'),
                          tooltip: 'Nota $n',
                        ),
                    ],
                    selected: {_nota},
                    onSelectionChanged: (s) => setState(() => _nota = s.first),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Já li este livro'),
                    value: _lido,
                    onChanged: (v) => setState(() => _lido = v),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const Key('campo-anotacoes'),
                    controller: _anotacoes,
                    maxLines: 4,
                    maxLength: 300,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Anotações (opcional)',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    key: const Key('botao-salvar'),
                    onPressed: _salvar,
                    child: Text(_editando ? 'Salvar alterações' : 'Salvar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
