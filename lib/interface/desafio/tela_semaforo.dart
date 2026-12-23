import 'package:material_ui/material_ui.dart';

import '../../dominio/semaforo_seguranca.dart';
import '../tema.dart';
import 'casca_desafio.dart';
import 'pecas_desafio.dart';

/// Desafio "Semáforo da segurança" (#60): a situação em cima, as três luzes no
/// meio e o retorno embaixo.
///
/// Cada luz tem texto, ícone e posição fixa, para ninguém depender da cor.
class TelaSemaforo extends TelaDesafio<DesafioSemaforo> {
  const TelaSemaforo({
    super.key,
    required super.modulo,
    required super.desafio,
    required super.aoConcluir,
    super.sorteio,
  });

  @override
  State<TelaSemaforo> createState() => _TelaSemaforoState();
}

class _TelaSemaforoState extends EstadoDesafio<TelaSemaforo> {
  late PartidaSemaforo _partida;

  @override
  void novaPartida() =>
      _partida = PartidaSemaforo(widget.desafio, sorteio: widget.sorteio);

  @override
  bool get comecou => _partida.respondidas > 0;

  @override
  int get erros => _partida.erros;

  @override
  String get resumo =>
      resumoComErros('Você avaliou ${_partida.total} situações', erros);

  @override
  String get elogioSemErros =>
      'Você já sabe quando seguir, quando ajustar e quando parar.';

  @override
  Iterable<String> get licoesParaRevisar => _partida.licoesParaRevisar;

  @override
  Widget construirJogo(BuildContext context) {
    final partida = _partida;
    final situacao = partida.situacao;
    final erro = partida.feedbackDoErro;

    return JogoComRetorno(
      jogo: (context, altura) => SingleChildScrollView(
        controller: rolagem,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CabecalhoFase(
              indice: partida.indiceFase,
              fases: widget.desafio.fases.length,
              titulo: partida.fase.cenario.titulo,
              feitos: partida.respondidas,
              total: partida.total,
              unidade: 'situações',
            ),
            const SizedBox(height: 16),
            _Situacao(cenario: partida.fase.cenario, texto: situacao.texto),
            const SizedBox(height: 16),
            Text(
              'Qual luz acende?',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            _Semaforo(
              partida: partida,
              // Em tela alta, as luzes crescem.
              tamanhoDaLuz: (altura * 0.085).clamp(52.0, 68.0),
              aoEscolher: (sinal) => setState(() => partida.escolher(sinal)),
            ),
          ],
        ),
      ),
      aviso: partida.respondida
          ? AvisoDesafio(
              acerto: true,
              titulo: 'Isso! ${situacao.sinal.rotulo}',
              texto: situacao.explicacao,
            )
          : erro == null
          ? null
          : AvisoDesafio(acerto: false, titulo: 'Ainda não', texto: erro),
      botao: partida.respondida
          ? botaoAvancar(
              fim: partida.ultimaSituacao,
              rotulo: 'Próxima situação',
              avancar: partida.avancar,
            )
          : null,
    );
  }
}

/// A situação da vez. A altura mínima evita que o semáforo pule de lugar entre
/// uma frase curta e uma longa.
class _Situacao extends StatelessWidget {
  const _Situacao({required this.cenario, required this.texto});

  final Cenario cenario;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 108),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cores.cartao,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.cores.bordaSuave),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: context.cores.verdeSuave,
            child: Icon(switch (cenario) {
              Cenario.rua => Icons.directions_run,
              Cenario.academia => Icons.fitness_center,
              Cenario.jogo => Icons.sports_soccer,
            }, color: context.cores.destaque),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                texto,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700, height: 1.35),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Semaforo extends StatelessWidget {
  const _Semaforo({
    required this.partida,
    required this.tamanhoDaLuz,
    required this.aoEscolher,
  });

  final PartidaSemaforo partida;
  final double tamanhoDaLuz;
  final ValueChanged<Sinal> aoEscolher;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Cores.semaforo,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            for (final sinal in Sinal.values)
              _Luz(
                key: ValueKey(sinal),
                sinal: sinal,
                tamanho: tamanhoDaLuz,
                acesa: partida.respondida && partida.situacao.sinal == sinal,
                tentada: partida.apagadas.contains(sinal),
                aoTocar: partida.respondida || partida.apagadas.contains(sinal)
                    ? null
                    : () => aoEscolher(sinal),
              ),
          ],
        ),
      ),
    );
  }
}

/// Uma luz e o que ela significa. A linha inteira é o botão.
class _Luz extends StatelessWidget {
  const _Luz({
    super.key,
    required this.sinal,
    required this.tamanho,
    required this.acesa,
    required this.tentada,
    required this.aoTocar,
  });

  final Sinal sinal;
  final double tamanho;

  /// Era a luz certa, e a pessoa acertou.
  final bool acesa;

  /// Foi escolhida por engano nesta situação.
  final bool tentada;

  /// Nulo quando a luz não pode mais ser escolhida.
  final VoidCallback? aoTocar;

  /// O aviso da jogada ocupa a parte de baixo da tela. Em celular pequeno,
  /// rola só o bastante para a luz tocada não ficar atrás dele.
  void _manterAVista(BuildContext context) {
    final semAnimacao = MediaQuery.disableAnimationsOf(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      final luz = context.findRenderObject()! as RenderBox;
      luz.showOnScreen(
        rect: (Offset.zero & luz.size).inflate(24),
        duration: semAnimacao
            ? Duration.zero
            : const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    const tinta = Cores.sobreSemaforo;
    final (cor, icone) = switch (sinal) {
      Sinal.pare => (Cores.luzPare, Icons.front_hand),
      Sinal.ajuste => (Cores.luzAjuste, Icons.build),
      Sinal.siga => (Cores.luzSiga, Icons.directions_walk),
    };
    final apagada = !acesa && aoTocar == null;
    final escolher = switch (aoTocar) {
      final aoTocar? => () {
        aoTocar();
        _manterAVista(context);
      },
      null => null,
    };

    return Semantics(
      button: true,
      enabled: aoTocar != null,
      label: [
        sinal.rotulo,
        sinal.quando,
        if (acesa) 'Luz certa',
        if (tentada) 'Já tentada',
      ].join('. '),
      onTap: escolher,
      excludeSemantics: true,
      child: InkWell(
        onTap: escolher,
        focusColor: tinta.withValues(alpha: 0.2),
        hoverColor: tinta.withValues(alpha: 0.08),
        splashColor: tinta.withValues(alpha: 0.12),
        highlightColor: tinta.withValues(alpha: 0.06),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              _Lampada(
                cor: cor,
                icone: tentada ? Icons.close : icone,
                tamanho: tamanho,
                brilho: acesa
                    ? 1
                    : apagada
                    ? 0.16
                    : 0.62,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Opacity(
                  opacity: apagada ? 0.6 : 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sinal.rotulo,
                        style: textos.titleMedium?.copyWith(
                          color: tinta,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        sinal.quando,
                        style: textos.bodySmall?.copyWith(color: tinta),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Lampada extends StatelessWidget {
  const _Lampada({
    required this.cor,
    required this.icone,
    required this.tamanho,
    required this.brilho,
  });

  final Color cor;
  final IconData icone;
  final double tamanho;

  /// De 0 (da cor da caixa) a 1 (acesa).
  final double brilho;

  @override
  Widget build(BuildContext context) {
    final acesa = brilho == 1;
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 250),
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Color.lerp(Cores.semaforo, cor, brilho),
        boxShadow: [
          BoxShadow(
            color: cor.withValues(alpha: acesa ? 0.65 : 0),
            blurRadius: 22,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Icon(
        icone,
        size: tamanho / 2,
        color: acesa ? Cores.sobreTrofeu : Cores.sobreSemaforo,
      ),
    );
  }
}
