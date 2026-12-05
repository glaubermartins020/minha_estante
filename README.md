# Minha Estante

Catálogo pessoal de livros em Flutter. Trabalho final de Desenvolvimento Mobile I.

Telas: lista (com estado vazio), detalhe e formulário (criação e edição).
Os dados ficam só em memória, sem persistência.

## Como rodar

O repositório traz apenas o código Dart. As pastas de plataforma são geradas pelo Flutter:

```bash
git clone <url-do-repositorio>
cd minha_estante
flutter create --platforms=android --project-name minha_estante .
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk
```

O APK sai em `build/app/outputs/flutter-apk/app-release.apk`.
Depois do `flutter create`, faça commit da pasta `android/` para que a tag/hash do relatório reproduza o mesmo build.

## Estrutura

```
lib/
  main.dart, app.dart, tema.dart
  modelos/livro.dart
  estado/catalogo.dart
  telas/lista_tela.dart, detalhe_tela.dart, formulario_tela.dart
  widgets/livro_card.dart, estado_vazio.dart
test/widget_test.dart
```
"# minha-estante-flutter" 
