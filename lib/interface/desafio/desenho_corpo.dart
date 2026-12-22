import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../dominio/mapa_corpo.dart';
import '../tema.dart';

/// Desenho do boneco do "Mapa do corpo", numa área de 200 × 400. É um esquema
/// didático, não uma figura anatômica exata.
///
/// Só a metade direita está escrita; a esquerda é o espelho dela.
abstract final class DesenhoCorpo {
  static const tamanho = Size(200, 400);
  static final cabeca = Rect.fromCenter(
    center: const Offset(100, 30),
    width: 40,
    height: 48,
  );

  static const _meioContorno = [
    Offset(109, 48), Offset(110, 64), Offset(126, 72), Offset(146, 78), //
    Offset(158, 92), Offset(163, 114), Offset(169, 142), Offset(174, 166),
    Offset(180, 192), Offset(184, 216), Offset(188, 234), Offset(182, 246),
    Offset(173, 240), Offset(170, 220), Offset(162, 194), Offset(154, 172),
    Offset(147, 148), Offset(141, 124), Offset(138, 150), Offset(134, 176),
    Offset(139, 204), Offset(142, 232), Offset(138, 262), Offset(131, 290),
    Offset(133, 316), Offset(129, 344), Offset(122, 368), Offset(124, 380),
    Offset(130, 390), Offset(112, 392), Offset(109, 372), Offset(107, 344),
    Offset(106, 316), Offset(106, 290), Offset(104, 256), Offset(101, 226),
  ];

  static const _meioMusculo = {
    Musculo.deltoide: [
      Offset(138, 78), Offset(150, 81), Offset(159, 94), Offset(162, 112), //
      Offset(155, 117), Offset(146, 106), Offset(140, 92),
    ],
    Musculo.peitoral: [
      Offset(102, 82), Offset(118, 77), Offset(134, 80), Offset(141, 98), //
      Offset(138, 112), Offset(122, 119), Offset(102, 114),
    ],
    Musculo.biceps: [
      Offset(147, 119), Offset(156, 121), Offset(164, 126), Offset(168, 145), //
      Offset(167, 160), Offset(157, 163), Offset(150, 148),
    ],
    Musculo.triceps: [
      Offset(147, 119), Offset(156, 121), Offset(164, 126), Offset(168, 145), //
      Offset(167, 160), Offset(157, 163), Offset(150, 148),
    ],
    Musculo.retoDoAbdome: [
      Offset(102, 124), Offset(117, 125), Offset(120, 150), Offset(119, 180), //
      Offset(112, 204), Offset(102, 212),
    ],
    Musculo.eretorDaEspinha: [
      Offset(102, 84), Offset(109, 90), Offset(114, 130), Offset(116, 170), //
      Offset(112, 192), Offset(102, 194),
    ],
    Musculo.gluteoMaximo: [
      Offset(102, 202), Offset(116, 197), Offset(133, 202), Offset(140, 220), //
      Offset(134, 238), Offset(114, 240), Offset(102, 232),
    ],
    Musculo.quadriceps: [
      Offset(108, 226), Offset(124, 214), Offset(138, 224), Offset(140, 244), //
      Offset(135, 270), Offset(126, 288), Offset(112, 288), Offset(106, 260),
    ],
    Musculo.isquiotibiais: [
      Offset(107, 250), Offset(122, 246), Offset(138, 244), Offset(135, 270), //
      Offset(128, 290), Offset(112, 291), Offset(107, 272),
    ],
    Musculo.panturrilha: [
      Offset(108, 304), Offset(119, 299), Offset(130, 308), Offset(131, 326), //
      Offset(125, 348), Offset(113, 350), Offset(108, 328),
    ],
  };

  static final List<Offset> contorno = _curva([
    ..._meioContorno,
    ..._espelhar(_meioContorno).reversed,
  ]);

  /// Os dois lados (direito e esquerdo do desenho) de cada músculo.
  static final Map<Musculo, List<List<Offset>>> regioes = {
    for (final MapEntry(key: musculo, value: pontos) in _meioMusculo.entries)
      musculo: [_curva(pontos), _curva(_espelhar(pontos))],
  };

  static Iterable<Musculo> daVista(VistaCorpo vista) =>
      Musculo.values.where((m) => m.vistas.contains(vista));

  /// Meio de cada lado do músculo, para a marca de certo ou errado.
  static List<Offset> centros(Musculo musculo) => [
    for (final lado in regioes[musculo]!)
      lado.fold(Offset.zero, (soma, p) => soma + p) / lado.length.toDouble(),
  ];

  /// Músculo no [ponto], ou o mais próximo até [tolerancia] de distância: em
  /// tela pequena, o dedo é maior do que o braço do boneco.
  static Musculo? musculoEm(
    Offset ponto,
    VistaCorpo vista, {
    double tolerancia = 0,
  }) {
    Musculo? maisPerto;
    var menor = tolerancia;
    for (final musculo in daVista(vista)) {
      for (final lado in regioes[musculo]!) {
        if (_contem(lado, ponto)) return musculo;
        final distancia = lado.map((p) => (p - ponto).distance).reduce(min);
        if (distancia <= menor) {
          menor = distancia;
          maisPerto = musculo;
        }
      }
    }
    return maisPerto;
  }

  static List<Offset> _espelhar(List<Offset> pontos) => [
    for (final p in pontos) Offset(tamanho.width - p.dx, p.dy),
  ];

  /// Curva fechada que passa pelos pontos (Catmull-Rom).
  static List<Offset> _curva(List<Offset> pontos) {
    const passos = 8;
    final n = pontos.length;
    return [
      for (var i = 0; i < n; i++)
        for (var passo = 0; passo < passos; passo++)
          _entre(
            pontos[(i - 1 + n) % n],
            pontos[i],
            pontos[(i + 1) % n],
            pontos[(i + 2) % n],
            passo / passos,
          ),
    ];
  }

  static Offset _entre(Offset a, Offset b, Offset c, Offset d, double t) =>
      (b * 2 +
          (c - a) * t +
          (a * 2 - b * 5 + c * 4 - d) * (t * t) +
          (b * 3 - a - c * 3 + d) * (t * t * t)) *
      0.5;

  /// Conta quantas bordas uma linha horizontal cruza à direita do ponto.
  static bool _contem(List<Offset> poligono, Offset p) {
    var dentro = false;
    for (var i = 0, j = poligono.length - 1; i < poligono.length; j = i++) {
      final (a, b) = (poligono[i], poligono[j]);
      if ((a.dy > p.dy) != (b.dy > p.dy) &&
          p.dx < (b.dx - a.dx) * (p.dy - a.dy) / (b.dy - a.dy) + a.dx) {
        dentro = !dentro;
      }
    }
    return dentro;
  }
}

/// Um lado do boneco, tocável. Quem usa leitor de tela ou teclado responde
/// pela lista da tela, então aqui não há semântica por músculo.
class BonecoCorpo extends StatelessWidget {
  const BonecoCorpo({
    super.key,
    required this.vista,
    required this.aoTocar,
    this.certo,
    this.errado,
  });

  final VistaCorpo vista;
  final ValueChanged<Musculo> aoTocar;
  final Musculo? certo;
  final Musculo? errado;

  /// Folga do toque, em pixels da tela.
  static const _folga = 16.0;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: DesenhoCorpo.tamanho.aspectRatio,
      child: LayoutBuilder(
        builder: (context, limites) {
          final escala = limites.maxWidth / DesenhoCorpo.tamanho.width;
          return MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: (toque) {
                final musculo = DesenhoCorpo.musculoEm(
                  toque.localPosition / escala,
                  vista,
                  tolerancia: _folga / escala,
                );
                if (musculo != null) aoTocar(musculo);
              },
              child: CustomPaint(
                size: Size.infinite,
                painter: _PintorCorpo(
                  vista: vista,
                  cores: context.cores,
                  certo: certo,
                  errado: errado,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PintorCorpo extends CustomPainter {
  const _PintorCorpo({
    required this.vista,
    required this.cores,
    required this.certo,
    required this.errado,
  });

  final VistaCorpo vista;
  final Cores cores;
  final Musculo? certo;
  final Musculo? errado;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / DesenhoCorpo.tamanho.width);
    final corpo = Paint()..color = cores.bloqueado;
    canvas
      ..drawPath(Path()..addPolygon(DesenhoCorpo.contorno, true), corpo)
      ..drawOval(DesenhoCorpo.cabeca, corpo);

    for (final musculo in DesenhoCorpo.daVista(vista)) {
      final cor = musculo == certo
          ? Cores.verde
          : musculo == errado
          ? cores.revisaoTinta
          : cores.caminho;
      for (final lado in DesenhoCorpo.regioes[musculo]!) {
        final forma = Path()..addPolygon(lado, true);
        canvas
          ..drawPath(forma, Paint()..color = cor)
          ..drawPath(
            forma,
            Paint()
              ..color = cores.cartao
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5,
          );
      }
    }
    if (certo case final musculo?) _marcar(canvas, musculo, acerto: true);
    if (errado case final musculo?) _marcar(canvas, musculo, acerto: false);
  }

  /// Certo e errado também têm forma, para não depender da cor.
  void _marcar(Canvas canvas, Musculo musculo, {required bool acerto}) {
    if (!musculo.vistas.contains(vista)) return;
    final traco = Paint()
      ..color = acerto ? Cores.sobreVerde : cores.revisaoFundo
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final c in DesenhoCorpo.centros(musculo)) {
      final marca = acerto
          ? (Path()
              ..moveTo(c.dx - 4.5, c.dy)
              ..lineTo(c.dx - 1, c.dy + 4)
              ..lineTo(c.dx + 5, c.dy - 4))
          : (Path()
              ..moveTo(c.dx - 4, c.dy - 4)
              ..lineTo(c.dx + 4, c.dy + 4)
              ..moveTo(c.dx + 4, c.dy - 4)
              ..lineTo(c.dx - 4, c.dy + 4));
      canvas.drawPath(marca, traco);
    }
  }

  @override
  bool shouldRepaint(_PintorCorpo antigo) =>
      antigo.vista != vista ||
      antigo.cores != cores ||
      antigo.certo != certo ||
      antigo.errado != errado;
}
