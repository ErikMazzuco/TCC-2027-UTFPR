import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../dominio/jogo_memoria.dart';
import '../../dominio/modulo.dart';
import '../tema.dart';
import 'pecas_desafio.dart';

/// Desafio "Jogo da memória" (#59): a mesa de cartas rola, e o retorno da
/// jogada fica embaixo, sempre à vista.
class TelaJogoMemoria extends StatefulWidget {
  const TelaJogoMemoria({
    super.key,
    required this.modulo,
    required this.desafio,
    required this.aoConcluir,
    this.sorteio,
  });

  final Modulo modulo;
  final DesafioMemoria desafio;

  /// Chamado a cada partida terminada, com o total de tentativas erradas.
  final Future<void> Function(int erros) aoConcluir;

  /// Fixo nos testes, para as cartas saírem sempre na mesma ordem.
  final Random? sorteio;

  @override
  State<TelaJogoMemoria> createState() => _TelaJogoMemoriaState();
}

class _TelaJogoMemoriaState extends State<TelaJogoMemoria> {
  late PartidaMemoria _partida = _novaPartida();
  final _rolagem = ScrollController();
  bool _terminou = false;
  bool _salvando = false;

  PartidaMemoria _novaPartida() =>
      PartidaMemoria(widget.desafio, sorteio: widget.sorteio);

  bool get _emAndamento => !_terminou && _partida.paresAchados > 0;

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  void _virar(int posicao) => setState(() => _partida.virar(posicao));

  void _proximaFase() {
    setState(_partida.avancar);
    if (_rolagem.hasClients) _rolagem.jumpTo(0);
  }

  Future<void> _finalizar() async {
    setState(() => _salvando = true);
    try {
      await widget.aoConcluir(_partida.erros);
    } finally {
      if (mounted) {
        setState(() {
          _salvando = false;
          _terminou = true;
        });
      }
    }
  }

  void _jogarDeNovo() => setState(() {
    _partida = _novaPartida();
    _terminou = false;
  });

  Future<void> _confirmarSaida() async {
    if (await confirmarSaidaDoDesafio(context) && mounted) {
      Navigator.of(context).pop(_terminou);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_emAndamento,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _confirmarSaida();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: CloseButton(
            onPressed: () => Navigator.of(context).maybePop(_terminou),
          ),
          title: Text(widget.desafio.titulo),
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: _terminou ? _resultado() : _jogo(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _resultado() => ResultadoDesafio(
    desafio: widget.desafio,
    // Errar é parte de um jogo da memória: o número fica como curiosidade.
    resumo: switch (_partida.erros) {
      0 => 'Você achou os ${widget.desafio.totalPares} pares de primeira!',
      1 => 'Você achou os ${widget.desafio.totalPares} pares e errou 1 vez.',
      final erros =>
        'Você achou os ${widget.desafio.totalPares} pares e errou $erros '
            'vezes.',
    },
    elogioSemErros:
        'Você já liga cada conceito de recuperação à sua descrição.',
    revisar: _partida.licoesParaRevisar
        .map(widget.modulo.buscarLicao)
        .nonNulls
        .toList(),
    aoJogarDeNovo: _jogarDeNovo,
  );

  Widget _jogo() {
    return LayoutBuilder(
      builder: (context, limites) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _mesa(context)),
          // Com letra grande, o retorno rola em vez de esconder as cartas.
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: limites.maxHeight * 0.45),
            child: SingleChildScrollView(child: _retorno()),
          ),
        ],
      ),
    );
  }

  Widget _mesa(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final partida = _partida;
    final total = widget.desafio.totalPares;
    final cartas = partida.cartas;
    const colunas = 2;

    return SingleChildScrollView(
      controller: _rolagem,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Fase ${partida.indiceFase + 1} de ${widget.desafio.fases.length} · '
            '${partida.fase.titulo}',
            style: textos.labelLarge?.copyWith(
              color: context.cores.destaque,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: partida.paresAchados / total,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: context.cores.bloqueado,
            semanticsLabel:
                'Progresso do desafio: ${partida.paresAchados} de $total pares',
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

  Widget _retorno() {
    final partida = _partida;
    final par = partida.ultimoPar;
    final erro = partida.feedbackDoErro;
    if (par == null && erro == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: par != null
                ? AvisoDesafio(
                    acerto: true,
                    titulo: 'Par certo! ${par.conceito}',
                    texto: par.explicacao,
                  )
                : AvisoDesafio(
                    acerto: false,
                    titulo: 'Não formam par',
                    texto: '$erro Toque em outra carta para continuar.',
                  ),
          ),
          if (partida.faseConcluida) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _salvando
                  ? null
                  : partida.ultimaFase
                  ? _finalizar
                  : _proximaFase,
              icon: Icon(partida.ultimaFase ? Icons.flag : Icons.arrow_forward),
              label: Text(
                partida.ultimaFase ? 'Ver resultado' : 'Próxima fase',
              ),
            ),
          ],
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
