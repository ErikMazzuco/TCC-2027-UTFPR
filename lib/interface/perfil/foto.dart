import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';

const _lado = 320;

/// Abre a galeria. Devolve nulo se a pessoa desistir.
Future<Uint8List?> escolherFotoDoAparelho() async {
  final arquivo = await ImagePicker().pickImage(source: ImageSource.gallery);
  return arquivo?.readAsBytes();
}

/// Corta a imagem em um quadrado central e reduz, para não encher o banco.
///
/// Como a imagem é redesenhada, dados escondidos no arquivo original, como a
/// localização de onde a foto foi tirada, não vão junto. Lança uma exceção se
/// o arquivo não for uma imagem.
Future<Uint8List> prepararFoto(Uint8List original) async {
  ui.ImmutableBuffer? buffer;
  ui.Codec? codec;
  ui.Image? imagem;
  ui.Image? quadrada;
  try {
    buffer = await ui.ImmutableBuffer.fromUint8List(original);
    codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (largura, altura) {
        final escala = min(1.0, _lado / min(largura, altura));
        return ui.TargetImageSize(
          width: max(1, (largura * escala).round()),
          height: max(1, (altura * escala).round()),
        );
      },
    );
    imagem = (await codec.getNextFrame()).image;
    final menor = min(imagem.width, imagem.height).toDouble();

    final gravador = ui.PictureRecorder();
    ui.Canvas(gravador).drawImageRect(
      imagem,
      ui.Rect.fromLTWH(
        (imagem.width - menor) / 2,
        (imagem.height - menor) / 2,
        menor,
        menor,
      ),
      ui.Rect.fromLTWH(0, 0, _lado.toDouble(), _lado.toDouble()),
      ui.Paint()..filterQuality = ui.FilterQuality.medium,
    );
    quadrada = await gravador.endRecording().toImage(_lado, _lado);
    final png = await quadrada.toByteData(format: ui.ImageByteFormat.png);
    return png!.buffer.asUint8List();
  } finally {
    quadrada?.dispose();
    imagem?.dispose();
    codec?.dispose();
    // instantiateImageCodecWithSize assume a posse do buffer quando tem sucesso.
    if (codec == null) buffer?.dispose();
  }
}
