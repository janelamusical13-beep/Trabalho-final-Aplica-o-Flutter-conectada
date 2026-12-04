import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

class ResultadoFoto {
  ResultadoFoto({this.path, this.aviso});

  final String? path;
  final String? aviso;
}

class ImagemService {
  ImagemService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<ResultadoFoto> escolherFoto(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 1280,
      );
      if (file == null) {
        return ResultadoFoto(
          aviso: 'Nenhuma foto selecionada. Você pode salvar sem foto.',
        );
      }
      return ResultadoFoto(path: file.path);
    } on PlatformException catch (e) {
      final negada =
          e.code.toLowerCase().contains('denied') ||
          e.code.toLowerCase().contains('permission');
      return ResultadoFoto(
        aviso: negada
            ? 'Permissão de câmera/galeria negada. Use "Salvar sem foto".'
            : 'Não foi possível acessar a câmera/galeria. Use "Salvar sem foto".',
      );
    } catch (_) {
      return ResultadoFoto(
        aviso: 'Falha ao obter foto. Você pode salvar sem foto.',
      );
    }
  }
}
