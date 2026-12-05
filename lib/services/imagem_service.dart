import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

enum ResultadoSelecaoImagem {
  selecionada,
  cancelada,
  permissaoNegadaOuIndisponivel,
}

class SelecaoImagemResposta {
  final ResultadoSelecaoImagem status;
  final String? caminhoArquivo;
  final String mensagem;

  const SelecaoImagemResposta({
    required this.status,
    this.caminhoArquivo,
    required this.mensagem,
  });
}

class ImagemService {
  final ImagePicker _picker;

  ImagemService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  Future<SelecaoImagemResposta> escolherImagem({
    ImageSource origem = ImageSource.gallery,
  }) async {
    try {
      final XFile? arquivo = await _picker.pickImage(
        source: origem,
        imageQuality: 75,
        maxWidth: 1080,
      );

      if (arquivo == null) {
        debugPrint('[ImagemService] Selecao cancelada pelo utilizador.');
        return const SelecaoImagemResposta(
          status: ResultadoSelecaoImagem.cancelada,
          mensagem: 'Nenhuma foto selecionada. Pode continuar sem foto.',
        );
      }

      debugPrint('[ImagemService] Foto obtida com sucesso.');
      return SelecaoImagemResposta(
        status: ResultadoSelecaoImagem.selecionada,
        caminhoArquivo: arquivo.path,
        mensagem: 'Foto anexada ao livro.',
      );
    } catch (_) {
      debugPrint(
          '[ImagemService] Acesso ao recurso de imagem indisponivel ou negado.');
      return const SelecaoImagemResposta(
        status: ResultadoSelecaoImagem.permissaoNegadaOuIndisponivel,
        mensagem:
            'Acesso a foto indisponivel ou negado. Pode guardar o livro sem foto ou verificar as definicoes do dispositivo.',
      );
    }
  }
}
