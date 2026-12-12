import 'dart:math';

import 'package:flutter/material.dart';

import '../../dominio/modulo.dart';
import '../icones_licao.dart';
import '../tema.dart';

const _margem = 92.0;
const _raio = 36.0;

/// Caminho ondulado que sai da placa do módulo, passa por cada lição e chega
/// ao módulo seguinte. O trecho já percorrido fica verde.
class CaminhoLicoes extends StatelessWidget {
  const CaminhoLicoes({
    super.key,
    required this.modulo,
    required this.concluidas,
    required this.aoAbrir,
    required this.aoTocarBloqueada,
    this.chaveAtual,
  });

  final Modulo modulo;
  final Set<String> concluidas;
  final ValueChanged<Licao> aoAbrir;

  /// Recebe o motivo de a parada ainda não abrir.
  final ValueChanged<String> aoTocarBloqueada;

  /// Vai na lição atual, para a tela poder rolar até ela.
  final Key? chaveAtual;

  @override
  Widget build(BuildContext context) {
    final atual = modulo.licaoAtual(concluidas);
    final paradas = modulo.licoes.length + 1; // as lições e o quiz
    // Cresce com a letra do aparelho, para os títulos longos caberem.
    final passo = max(136.0, MediaQuery.textScalerOf(context).scale(120));
    final altura = _margem * 2 + passo * (paradas - 1);
    final percorrido = atual == null
        ? paradas
        : modulo.licoes.indexOf(atual) + 1;

    return LayoutBuilder(
      builder: (context, limites) {
        final largura = limites.maxWidth;
        final desvio = min(largura * 0.22, 84.0);
        final centros = [
          for (var i = 0; i < paradas; i++)
            Offset(
              largura / 2 + (i.isEven ? -desvio : desvio),
              _margem + passo * i,
            ),
        ];

        return SizedBox(
          height: altura,
          child: Stack(
            children: [
              Positioned.fill(
                child: TweenAnimationBuilder(
                  tween: Tween(end: percorrido.toDouble()),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeInOut,
                  builder: (_, valor, _) => CustomPaint(
                    painter: _PintorCaminho(
                      pontos: [
                        // Começa logo abaixo do relevo da placa do módulo.
                        Offset(largura / 2, 6),
                        ...centros,
                        Offset(largura / 2, altura),
                      ],
                      percorrido: valor,
                    ),
                  ),
                ),
              ),
              for (final (i, licao) in modulo.licoes.indexed)
                _posicionar(
                  centros[i],
                  largura,
                  passo,
                  _Parada(
                    key: licao == atual ? chaveAtual : null,
                    aDireita: i.isOdd,
                    icone: iconeDaLicao(licao.id),
                    titulo: licao.titulo,
                    situacao: modulo.situacao(licao, concluidas),
                    detalhe: switch (modulo.situacao(licao, concluidas)) {
                      SituacaoLicao.concluida => 'Concluída',
                      SituacaoLicao.atual =>
                        i == 0 ? 'Comece aqui' : 'Continue aqui',
                      SituacaoLicao.bloqueada => null,
                    },
                    aoTocar: () =>
                        modulo.situacao(licao, concluidas) ==
                            SituacaoLicao.bloqueada
                        ? aoTocarBloqueada(
                            'Conclua "${modulo.licoes[i - 1].titulo}" '
                            'para abrir esta lição.',
                          )
                        : aoAbrir(licao),
                  ),
                ),
              _posicionar(
                centros.last,
                largura,
                passo,
                _Parada(
                  aDireita: (paradas - 1).isOdd,
                  icone: Icons.quiz,
                  titulo: 'Quiz do módulo',
                  situacao: SituacaoLicao.bloqueada,
                  detalhe: 'Em breve',
                  aoTocar: () =>
                      aoTocarBloqueada('O quiz deste módulo chega em breve.'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// O botão fica sobre a curva e o texto ocupa o lado livre.
  Widget _posicionar(
    Offset centro,
    double largura,
    double passo,
    _Parada parada,
  ) {
    final ateABorda = parada.aDireita ? largura - centro.dx : centro.dx;
    return Positioned(
      top: centro.dy - passo / 2,
      height: passo,
      left: parada.aDireita ? 0 : ateABorda - _raio,
      right: parada.aDireita ? ateABorda - _raio : 0,
      child: parada,
    );
  }
}

class _Parada extends StatelessWidget {
  const _Parada({
    super.key,
    required this.aDireita,
    required this.icone,
    required this.titulo,
    required this.situacao,
    required this.detalhe,
    required this.aoTocar,
  });

  final bool aDireita;
  final IconData icone;
  final String titulo;
  final SituacaoLicao situacao;
  final String? detalhe;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final aberta = situacao != SituacaoLicao.bloqueada;
    final alinhamento = aDireita ? TextAlign.right : TextAlign.left;

    final botao = Container(
      width: _raio * 2,
      height: _raio * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          // Anel que destaca a lição da vez.
          if (situacao == SituacaoLicao.atual)
            const BoxShadow(
              color: Cores.trofeu,
              spreadRadius: 6,
              offset: Offset(0, 3),
            ),
          BoxShadow(
            color: aberta ? Cores.verdeEscuro : Cores.bloqueadoEscuro,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: aberta ? Cores.verde : Cores.bloqueado,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: aoTocar,
          child: Icon(
            situacao == SituacaoLicao.concluida ? Icons.check : icone,
            size: 32,
            color: aberta ? Colors.white : Cores.tintaSuave,
          ),
        ),
      ),
    );

    final texto = Expanded(
      child: GestureDetector(
        excludeFromSemantics: true,
        onTap: aoTocar,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: aDireita
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              textAlign: alinhamento,
              style: textos.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.2,
                color: aberta ? Cores.tinta : Cores.tintaSuave,
              ),
            ),
            if (detalhe case final detalhe?)
              Text(
                detalhe,
                textAlign: alinhamento,
                style: textos.labelLarge?.copyWith(
                  color: aberta ? Cores.verde : Cores.tintaSuave,
                ),
              ),
          ],
        ),
      ),
    );

    const espaco = SizedBox(width: 18);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Row(
          children: aDireita ? [texto, espaco, botao] : [botao, espaco, texto],
        ),
      ),
    );
  }
}

class _PintorCaminho extends CustomPainter {
  const _PintorCaminho({required this.pontos, required this.percorrido});

  final List<Offset> pontos;

  /// Quantos trechos estão verdes. A parte decimal pinta um trecho pela metade
  /// durante a animação.
  final double percorrido;

  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;

    for (var i = 0; i < pontos.length - 1; i++) {
      final (a, b) = (pontos[i], pontos[i + 1]);
      final meio = (a.dy + b.dy) / 2;
      // Sai e chega na vertical, o que emenda os trechos em uma onda só.
      final trecho = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(a.dx, meio, b.dx, meio, b.dx, b.dy);
      canvas.drawPath(trecho, pincel..color = Cores.bloqueado);

      final parte = (percorrido - i).clamp(0.0, 1.0);
      if (parte == 0) continue;
      final medida = trecho.computeMetrics().first;
      canvas.drawPath(
        medida.extractPath(0, medida.length * parte),
        pincel..color = Cores.caminho,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorCaminho antigo) =>
      antigo.percorrido != percorrido || antigo.pontos.last != pontos.last;
}
