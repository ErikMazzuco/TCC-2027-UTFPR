import 'dart:math';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../../dominio/modulo.dart';
import '../../dominio/quiz.dart';
import '../icones_licao.dart';
import '../tema.dart';

const _margem = 92.0;
const _raio = 36.0;

/// Caminho ondulado que sai da placa do módulo, passa por cada lição e pelo
/// quiz final até chegar ao módulo seguinte. O trecho já percorrido fica verde.
class CaminhoLicoes extends StatelessWidget {
  const CaminhoLicoes({
    super.key,
    required this.modulo,
    required this.concluidas,
    required this.aoAbrir,
    required this.aoTocarBloqueada,
    this.resultadoQuiz,
    this.aoAbrirQuiz,
    this.chaveAtual,
  });

  final Modulo modulo;
  final Set<String> concluidas;
  final ValueChanged<Licao> aoAbrir;
  final ResultadoQuiz? resultadoQuiz;
  final ValueChanged<QuizModulo>? aoAbrirQuiz;

  /// Recebe o motivo de a parada ainda não abrir.
  final ValueChanged<String> aoTocarBloqueada;

  /// Vai na parada atual (próxima lição ou quiz liberado), para rolar até ela.
  final Key? chaveAtual;

  @override
  Widget build(BuildContext context) {
    final atual = modulo.licaoAtual(concluidas);
    final quiz = modulo.quiz;
    final situacaoQuiz = modulo.situacaoQuiz(concluidas, resultadoQuiz);
    final paradas = modulo.licoes.length + 1; // as lições e o quiz
    // Cresce com a letra do aparelho, para títulos e legendas longas caberem.
    final passo = max(144.0, MediaQuery.textScalerOf(context).scale(140));
    final altura = _margem * 2 + passo * (paradas - 1);

    // Pinta os trechos até a parada ativa; o trecho após o quiz só fica verde
    // depois da aprovação no quiz.
    final percorrido = atual != null
        ? modulo.licoes.indexOf(atual) + 1
        : (situacaoQuiz == SituacaoLicao.concluida ? paradas + 1 : paradas);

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
                    aoTocar: () {
                      final situacao = modulo.situacao(licao, concluidas);
                      if (situacao == SituacaoLicao.bloqueada) {
                        final anterior = i > 0
                            ? modulo.licoes[i - 1].titulo
                            : 'a lição anterior';
                        aoTocarBloqueada(
                          'Conclua "$anterior" para abrir esta lição.',
                        );
                      } else {
                        aoAbrir(licao);
                      }
                    },
                  ),
                ),
              _posicionar(
                centros.last,
                largura,
                passo,
                _Parada(
                  key:
                      atual == null && situacaoQuiz == SituacaoLicao.atual
                          ? chaveAtual
                          : null,
                  aDireita: (paradas - 1).isOdd,
                  icone: Icons.quiz,
                  titulo: 'Quiz do módulo',
                  situacao: situacaoQuiz,
                  detalhe: _detalheQuiz(quiz, situacaoQuiz, resultadoQuiz),
                  aoTocar: () {
                    if (quiz == null) {
                      aoTocarBloqueada('O quiz deste módulo chega em breve.');
                      return;
                    }
                    if (situacaoQuiz == SituacaoLicao.bloqueada) {
                      aoTocarBloqueada(
                        'Conclua todas as lições do módulo para liberar o quiz.',
                      );
                      return;
                    }
                    aoAbrirQuiz?.call(quiz);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static String? _detalheQuiz(
    QuizModulo? quiz,
    SituacaoLicao situacao,
    ResultadoQuiz? resultado,
  ) {
    if (quiz == null) return 'Em breve';
    return switch (situacao) {
      SituacaoLicao.concluida =>
        'Aprovado (${resultado!.melhorAcertos}/${quiz.totalPerguntas})',
      SituacaoLicao.atual =>
        resultado != null
            ? 'Melhor marca: ${resultado.melhorAcertos}/${quiz.totalPerguntas}'
            : 'Responder agora',
      SituacaoLicao.bloqueada => 'Libera após as lições',
    };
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
    final rotuloAcessivel = detalhe == null ? titulo : '$titulo. $detalhe';

    final botao = Container(
      width: _raio * 2,
      height: _raio * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          // Anel que destaca a parada da vez.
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
        label: rotuloAcessivel,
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
      antigo.percorrido != percorrido || !listEquals(antigo.pontos, pontos);
}
