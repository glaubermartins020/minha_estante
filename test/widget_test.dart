import 'package:flutter_test/flutter_test.dart';
import 'package:minha_estante/app.dart';
import 'package:minha_estante/modelos/livro.dart';

void main() {
  test('Cria modelo Livro com campos atuais e copyWith', () {
    final livro = Livro(
      id: '1',
      ownerId: 'user-1',
      titulo: 'Clean Architecture',
      autor: 'Robert C. Martin',
      statusLeitura: 'Lendo',
      caminhoImagem: null,
      origem: OrigemDado.remoto,
    );

    expect(livro.titulo, 'Clean Architecture');
    expect(livro.statusLeitura, 'Lendo');

    final atualizado = livro.copyWith(statusLeitura: 'Lido');
    expect(atualizado.statusLeitura, 'Lido');
  });

  testWidgets('Instancia MinhaEstanteApp sem erro de tipo',
      (WidgetTester tester) async {
    const app = MinhaEstanteApp();
    expect(app, isA<MinhaEstanteApp>());
  });
}
