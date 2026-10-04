# Relatório do trabalho final
**Desenvolvimento Mobile I — Catálogo Pessoal em Flutter**

Nome: [PREENCHER] · Matrícula: [PREENCHER] · Turma: [PREENCHER] · 2º semestre / 2026
Aplicativo: Minha Estante

> Texto-base para colar no modelo. O que está entre [PREENCHER] depende de coisas que só
> você tem (versões, hash, prints, saídas de terminal). Não invente evidência: rode, capture e cole.

## 1 Identificação e resumo

**Domínio e problema.** Catálogo pessoal de livros. Quem lê bastante costuma perder o controle do que já leu, do que achou e do que quer lembrar de cada livro. O app permite cadastrar livros com título, autor, gênero, nota de 1 a 5, situação de leitura e anotações, e consultar tudo numa lista só. O público é o próprio leitor, em uso individual.

**Fluxo principal.** A lista é a tela inicial. Tocar em um livro abre o detalhe. Do detalhe, o botão de lápis abre o formulário preenchido para edição. Da lista, o botão "Novo livro" (ou "Adicionar livro", no estado vazio) abre o formulário em branco. Ao salvar, o app volta à tela anterior e mostra uma mensagem de confirmação.

**Escopo do M1.** Implementado: lista com estado vazio, detalhe, formulário com validação, criação e edição com estado local em memória, tema claro e escuro. Fora do escopo (evolução futura): persistência em disco, remoção de itens, busca e filtros, imagens de capa.

## 2 Repositório, versão e execução

| Item | Valor |
|---|---|
| Repositório | [PREENCHER: URL] |
| Tag ou hash | [PREENCHER: saída de `git rev-parse --short HEAD`] |
| Flutter | [PREENCHER: `flutter --version`] |
| Dart | [PREENCHER: `flutter --version`] |
| Artefato Android | app-release.apk, gerado por `flutter build apk` [PREENCHER: tamanho e confirmação] |

**Como reproduzir.** Clonar o repositório, entrar na pasta e rodar `flutter create --platforms=android --project-name minha_estante .` (gera a pasta `android/`, se ela não estiver versionada), depois `flutter pub get`, `flutter analyze`, `flutter test` e `flutter run`. Não há chaves, contas ou serviços externos.

**Verificação da versão.** Todas as capturas e saídas deste documento foram feitas no commit [PREENCHER: hash], conferido com `git status` limpo antes de gerar as imagens.

## 3 Matriz de requisitos

| Nº | Requisito | Evidência no PDF | Arquivo ou classe |
|---|---|---|---|
| 1 | identificação, objetivo e fluxo | Seção 1 | — |
| 2 | repositório, versão e instruções | Seção 2 | README.md |
| 3 | execução e artefato Android | Seção 2 e 5 (saída do build) | build/app/outputs/flutter-apk |
| 4 | duas ou mais telas e navegação | Evidência B | ListaTela, DetalheTela, FormularioTela |
| 5 | coleção dinâmica e estado vazio | Evidência A | ListaTela, EstadoVazio, Catalogo |
| 6 | detalhe do item selecionado | Evidência B | DetalheTela |
| 7 | formulário e validação | Evidência C | FormularioTela |
| 8 | criação e edição no estado local | Evidência D | Catalogo.adicionar / atualizar |
| 9 | modelo e widgets organizados | Seção 5 | Livro, LivroCard, EstadoVazio |
| 10 | dois espaços sem overflow | Evidência E | ConstrainedBox + ListView/SingleChildScrollView |
| 11 | tema e acessibilidade | Evidência E e texto de acessibilidade | tema.dart, Semantics |
| 12 | análise e teste de widget | Seção 5 | test/widget_test.dart |
| 13 | decisões, fontes e autoria | Seção 6 | — |

## 4 Evidências visuais e funcionais

**Evidência A — estado vazio e coleção.** [PREENCHER: print 1 com o app recém-aberto; print 2 com dois ou três livros]. Legenda: o primeiro print é a primeira abertura, sem dados; o segundo, depois de cadastrar livros pelo formulário. Arquivos: `lista_tela.dart` (alterna entre `EstadoVazio` e a coleção conforme `Catalogo.vazio`).

**Evidência B — navegação e detalhe.** [PREENCHER: print da lista com o item tocado e print do detalhe]. Origem: `ListaTela`; destino: `DetalheTela`, que recebe o id do livro e lê o item direto do `Catalogo`.

**Evidência C — formulário e validação.** [PREENCHER: print com os três erros ("Informe o título", "Informe o autor", "Informe o gênero") e print de um envio válido]. A validação está em `FormularioTela._obrigatorio`: campos obrigatórios, ignorando espaços, e título com pelo menos 2 caracteres.

**Evidência D — criação e edição.** [PREENCHER: sequência curta de 3 prints: lista com um livro, formulário de edição, lista com o título alterado]. O `Catalogo` chama `notifyListeners()` e a lista e o detalhe se reconstroem via `ListenableBuilder`.

**Evidência E — dois espaços de tela.** [PREENCHER: mesma tela no celular em retrato e em outro espaço, por exemplo tablet ou celular em paisagem, com um título longo cadastrado]. O layout evita overflow porque o conteúdo fica dentro de `ConstrainedBox` com largura máxima, as telas de detalhe e formulário rolam com `SingleChildScrollView`, a lista usa `ListView`, e título e autor usam `maxLines` com `ellipsis`. O teste "lista e formulário não estouram em dois tamanhos de tela" confere isso em 360×640 e 1024×768.

**Acessibilidade.** Verificado: botão de editar com `tooltip` ("Editar livro"); nota lida como "Nota 4 de 5" por `Semantics`, em vez de ícones soltos; ícones decorativos fora da árvore semântica (`ExcludeSemantics`); segmentos de nota com tooltip; alvos de toque de pelo menos 48 dp (botões com altura 52, `ListTile`, `IconButton`); contraste vindo do `ColorScheme.fromSeed` do Material 3, nos modos claro e escuro. [PREENCHER: marque só o que você de fato conferiu, por exemplo com o TalkBack ligado ou o Accessibility Scanner, e cite a figura.]

## 5 Organização e qualidade

**Estrutura.** `modelos/` guarda `Livro`; `estado/` guarda `Catalogo` (ChangeNotifier, sem pacotes externos); `telas/` tem as três telas; `widgets/` tem `LivroCard` e `EstadoVazio`; `tema.dart` define os temas claro e escuro.

**Decisão de componentização.** `LivroCard` foi extraído de `ListaTela` porque o cartão tem layout próprio (avatar com inicial, título e subtítulo truncados, nota com rótulo semântico) e se repete para cada item. Assim a tela só decide a lista e a navegação, e a acessibilidade do item fica num lugar só.

**Análise, teste e build.** [PREENCHER: cole as saídas reais, legíveis, de `flutter analyze` ("No issues found!"), `flutter test` ("All tests passed!") e `flutter build apk`.] O teste relevante é `test/widget_test.dart`: verifica o estado vazio, as mensagens de validação com formulário em branco, o fluxo criar → abrir detalhe → editar → ver o título novo na lista, e a ausência de exceções de layout em dois tamanhos.

## 6 Decisões, dificuldade, fontes e autoria

**Decisão técnica.** Usei `ChangeNotifier` com `ListenableBuilder` em vez de `setState` espalhado ou de um pacote de estado. Consequência: lista e detalhe sempre refletem o mesmo `Catalogo`, e uma edição feita no formulário aparece nas duas telas sem passar dados de volta manualmente. O custo é passar o `Catalogo` por construtor entre as telas.

**Dificuldade e solução.** [PREENCHER com algo que realmente aconteceu no seu desenvolvimento: o erro ou comportamento observado, como você investigou e o que mudou no código. Só escreva o que você viveu.]

**Fontes e recursos externos.** Documentação oficial do Flutter e do Dart (docs.flutter.dev, api.flutter.dev), em especial Forms/Validation, Navigation e ChangeNotifier. Nenhuma biblioteca além do SDK e do `flutter_lints`. Sem imagens externas. [PREENCHER: liste também qualquer outra ferramenta de apoio que você tenha usado, incluindo assistentes de IA — o modelo pede que todas as contribuições externas sejam informadas.]

**Declaração.** Declaro que este relatório descreve a versão identificada do meu projeto, que as fontes e contribuições externas foram informadas e que não publiquei chaves, senhas, tokens ou outros segredos.

[nome completo]
