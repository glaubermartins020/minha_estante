import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minha_estante/app.dart';
import 'package:minha_estante/estado/catalogo.dart';
import 'package:minha_estante/modelos/livro.dart';

Future<void> preencher(
  WidgetTester tester, {
  required String titulo,
  required String autor,
  required String genero,
}) async {
  await tester.enterText(find.byKey(const Key('campo-titulo')), titulo);
  await tester.enterText(find.byKey(const Key('campo-autor')), autor);
  await tester.enterText(find.byKey(const Key('campo-genero')), genero);
}

Future<void> salvar(WidgetTester tester) async {
  final botao = find.byKey(const Key('botao-salvar'));
  await tester.ensureVisible(botao);
  await tester.tap(botao);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('mostra o estado vazio quando não há livros', (tester) async {
    await tester.pumpWidget(const EstanteApp());

    expect(find.text('Sua estante está vazia'), findsOneWidget);
    expect(find.text('Adicionar livro'), findsOneWidget);
  });

  testWidgets('formulário vazio mostra mensagens e não salva', (tester) async {
    await tester.pumpWidget(const EstanteApp());
    await tester.tap(find.text('Adicionar livro'));
    await tester.pumpAndSettle();

    await salvar(tester);

    expect(find.text('Informe o título'), findsOneWidget);
    expect(find.text('Informe o autor'), findsOneWidget);
    expect(find.text('Informe o gênero'), findsOneWidget);
    expect(find.text('Novo livro'), findsOneWidget);
  });

  testWidgets('cria um livro, abre o detalhe e edita', (tester) async {
    await tester.pumpWidget(const EstanteApp());

    await tester.tap(find.text('Adicionar livro'));
    await tester.pumpAndSettle();
    await preencher(
      tester,
      titulo: 'Dom Casmurro',
      autor: 'Machado de Assis',
      genero: 'Romance',
    );
    await salvar(tester);

    expect(find.text('Sua estante está vazia'), findsNothing);
    expect(find.text('Dom Casmurro'), findsOneWidget);
    expect(find.text('Livro adicionado'), findsOneWidget);

    await tester.tap(find.text('Dom Casmurro'));
    await tester.pumpAndSettle();
    expect(find.text('Machado de Assis'), findsOneWidget);

    await tester.tap(find.byTooltip('Editar livro'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('campo-titulo')),
      'Memórias Póstumas',
    );
    await salvar(tester);

    expect(find.text('Memórias Póstumas'), findsOneWidget);
    expect(find.text('Dom Casmurro'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Memórias Póstumas'), findsOneWidget);
  });

  testWidgets('lista e formulário não estouram em dois tamanhos de tela',
      (tester) async {
    final catalogo = Catalogo([
      const Livro(
        id: 'a',
        titulo: 'Um título bem longo para testar a quebra de linha na lista',
        autor: 'Autor com nome igualmente comprido da Silva Pereira',
        genero: 'Ficção científica',
        nota: 5,
        lido: true,
      ),
    ]);
    addTearDown(tester.view.reset);

    for (final tamanho in const [Size(360, 640), Size(1024, 768)]) {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = tamanho;
      await tester.pumpWidget(
        EstanteApp(key: ValueKey(tamanho), catalogo: catalogo),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('botao-novo')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
