import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../dominio/jogo_memoria.dart';
import '../tema.dart';
import 'casca_desafio.dart';
import 'pecas_desafio.dart';

/// Desafio "Jogo da memória" (#59): a mesa de cartas rola, e o retorno da
/// jogada fica embaixo, sempre à vista.
class TelaJogoMemoria extends TelaDesafio<DesafioMemoria> {
  const TelaJogoMemoria({
    super.key,
    required super.modulo,
    required super.desafio,
    required super.aoConcluir,
    super.sorteio,
  });

  @override
  State<TelaJogoMemoria> createState() => _TelaJogoMemoriaState();
}

class _TelaJogoMemoriaState extends EstadoDesafio<TelaJogoMemoria> {
  late PartidaMemoria _partida;

  @override
  void novaPartida() =>
      _partida = PartidaMemoria(widget.desafio, sorteio: widget.sorteio);

  @override
  bool get comecou => _partida.paresAchados > 0;

  @override
  int get erros => _partida.erros;

  /// Errar é parte de um jogo da memória: o número fica como curiosidade.
  @override
  String get resumo {
    final pares = 'Você achou os ${widget.desafio.totalPares} pares';
    return switch (erros) {
      0 => '$pares de primeira!',
      1 => '$pares e errou 1 vez.',
      _ => '$pares e errou $erros vezes.',
    };
  }

  @override
  String get elogioSemErros =>
      'Você já liga cada conceito de recuperação à sua descrição.';

  @override
  Iterable<String> get licoesParaRevisar => _partida.licoesParaRevisar;

  void _virar(int posicao) => setState(() => _partida.virar(posicao));

  @override
  Widget construirJogo(BuildContext context) {
    final partida = _partida;
    final par = partida.ultimoPar;
    final erro = partida.feedbackDoErro;

    return JogoComRetorno(
      jogo: (context, _) => _mesa(context),
      aviso: par != null
          ? AvisoDesafio(
              acerto: true,
              titulo: 'Par certo! ${par.conceito}',
              texto: par.explicacao,
            )
          : erro == null
          ? null
          : AvisoDesafio(
              acerto: false,
              titulo: 'Não formam par',
              texto: '$erro Toque em outra carta para continuar.',
            ),
      botao: partida.faseConcluida
          ? botaoAvancar(
              fim: partida.ultimaFase,
              rotulo: 'Próxima fase',
              avancar: partida.avancar,
            )
          : null,
    );
  }

  Widget _mesa(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final partida = _partida;
    final cartas = partida.cartas;
    const colunas = 2;

    return SingleChildScrollView(
      controller: rolagem,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CabecalhoFase(
            indice: partida.indiceFase,
            fases: widget.desafio.fases.length,
            titulo: partida.fase.titulo,
            feitos: partida.paresAchados,
            total: widget.desafio.totalPares,
            unidade: 'pares',
          ),
          const SizedBox(height: 16),
          Text(
            'Junte cada conceito à sua descrição.',
            style: textos.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Vire duas cartas por vez.',
            style: textos.bodySmall?.copyWith(color: context.cores.tintaSuave),
          ),
          const SizedBox(height: 16),
          for (var linha = 0; linha < cartas.length; linha += colunas)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = linha; i < linha + colunas; i++) ...[
                      if (i > linha) const SizedBox(width: 10),
                      Expanded(
                        child: _Carta(
                          // A fase entra na chave para as cartas novas já
                          // chegarem viradas para baixo, sem animação.
                          key: ValueKey('carta-${partida.indiceFase}-$i'),
                          numero: i + 1,
                          carta: cartas[i],
                          aberta: partida.aberta(i),
                          achada: partida.achada(i),
                          errada:
                              partida.naoCombinou &&
                              partida.aberta(i) &&
                              !partida.achada(i),
                          aoTocar: () => _virar(i),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Uma carta que vira. O texto ocupa o lugar dele mesmo com a carta fechada,
/// para a mesa não mudar de tamanho a cada jogada.
class _Carta extends StatelessWidget {
  const _Carta({
    super.key,
    required this.numero,
    required this.carta,
    required this.aberta,
    required this.achada,
    required this.errada,
    required this.aoTocar,
  });

  final int numero;
  final CartaMemoria carta;
  final bool aberta;
  final bool achada;
  final bool errada;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final semAnimacao = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      button: !achada,
      enabled: !achada,
      label: aberta
          ? 'Carta $numero: ${carta.texto}${achada ? '. Par achado' : ''}'
          : 'Carta $numero, virada para baixo',
      onTap: achada ? null : aoTocar,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: aberta ? 1 : 0),
        duration: semAnimacao
            ? Duration.zero
            : const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
        builder: (context, t, _) {
          final frente = t >= 0.5;
          return Transform(
            alignment: Alignment.center,
            // Gira até ficar de lado, troca a face e volta.
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0015)
              ..rotateY((frente ? t - 1 : t) * pi),
            child: _face(context, frente: frente),
          );
        },
      ),
    );
  }

  Widget _face(BuildContext context, {required bool frente}) {
    final textos = Theme.of(context).textTheme;
    final cores = context.cores;
    final (fundo, borda) = switch ((frente, achada, errada)) {
      (false, _, _) => (Cores.verde, cores.verdeEscuro),
      (_, true, _) => (cores.verdeSuave, cores.destaque),
      (_, _, true) => (cores.revisaoFundo, cores.revisaoTinta),
      _ => (cores.cartao, cores.destaque),
    };
    final raio = BorderRadius.circular(14);

    return Material(
      color: fundo,
      shape: RoundedRectangleBorder(
        borderRadius: raio,
        side: BorderSide(color: borda, width: 1.5),
      ),
      child: InkWell(
        borderRadius: raio,
        onTap: achada ? null : aoTocar,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 88),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
                child: Visibility.maintain(
                  visible: frente,
                  child: Text(
                    carta.texto,
                    textAlign: TextAlign.center,
                    style: carta.ehConceito
                        ? textos.titleSmall?.copyWith(
                            color: cores.destaque,
                            fontWeight: FontWeight.w800,
                          )
                        : textos.bodyMedium?.copyWith(color: cores.tinta),
                  ),
                ),
              ),
              if (!frente)
                Text(
                  '?',
                  style: textos.headlineSmall?.copyWith(
                    color: Cores.sobreVerde,
                    fontWeight: FontWeight.w800,
                  ),
                )
              else if (achada || errada)
                Positioned(
                  top: 4,
                  right: 4,
                  child: Icon(
                    achada ? Icons.check_circle : Icons.close,
                    size: 16,
                    color: borda,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
