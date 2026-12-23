import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../dominio/desafio.dart';
import '../tema.dart';
import 'casca_desafio.dart';
import 'pecas_desafio.dart';

/// Desafio "Ligue os pares" (#25): duas colunas, toca-se um item de cada lado.
///
/// Sem cronômetro e sem vidas. O par errado treme, e aparece o que o conceito
/// escolhido significa. Certo e errado nunca dependem só da cor: há ícone,
/// texto e anúncio para o leitor de tela.
class TelaLigueOsPares extends TelaDesafio<DesafioPares> {
  const TelaLigueOsPares({
    super.key,
    required super.modulo,
    required super.desafio,
    required super.aoConcluir,
    super.sorteio,
  });

  @override
  State<TelaLigueOsPares> createState() => _TelaLigueOsParesState();
}

class _TelaLigueOsParesState extends EstadoDesafio<TelaLigueOsPares> {
  late PartidaPares _partida;

  /// Mensagem da última jogada errada, com o par que tremeu.
  Errou? _ultimoErro;
  (int, int)? _parQueTremeu;
  int _tremidas = 0;

  @override
  void novaPartida() {
    _partida = PartidaPares(widget.desafio, sorteio: widget.sorteio);
    _limparErro();
  }

  void _limparErro() {
    _ultimoErro = null;
    _parQueTremeu = null;
  }

  @override
  bool get comecou => _partida.indiceFase > 0 || _partida.ligados.isNotEmpty;

  @override
  int get erros => _partida.erros;

  @override
  String get resumo =>
      resumoComErros('Você ligou os ${widget.desafio.totalPares} pares', erros);

  @override
  String get elogioSemErros =>
      'Você já reconhece os conceitos do módulo no dia a dia.';

  @override
  Iterable<String> get licoesParaRevisar => [
    for (final (i, fase) in widget.desafio.fases.indexed)
      if (_partida.errosPorFase[i] > 0) fase.licaoId,
  ];

  void _tocar({int? esquerda, int? direita}) {
    final antes = (_partida.escolhaEsquerda, _partida.escolhaDireita);
    final jogada = esquerda != null
        ? _partida.tocarEsquerda(esquerda)
        : _partida.tocarDireita(direita!);
    setState(() {
      switch (jogada) {
        case Selecionou():
          break;
        case Acertou():
          _ultimoErro = null;
        case Errou():
          _ultimoErro = jogada;
          _parQueTremeu = (esquerda ?? antes.$1!, direita ?? antes.$2!);
          _tremidas++;
      }
    });
  }

  void _proximaFase() {
    _partida.avancar();
    _limparErro();
  }

  @override
  Widget construirJogo(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final partida = _partida;
    final fase = partida.fase;
    final feitos = [
      for (var i = 0; i < partida.indiceFase; i++)
        widget.desafio.fases[i].conceitos.length,
    ].fold(0, (a, b) => a + b);

    return ListView(
      controller: rolagem,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        CabecalhoFase(
          indice: partida.indiceFase,
          fases: widget.desafio.fases.length,
          titulo: fase.titulo,
          feitos: feitos + partida.ligados.length,
          total: widget.desafio.totalPares,
          unidade: 'pares',
        ),
        const SizedBox(height: 16),
        Text(
          fase.instrucao,
          style: textos.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Toque num item de cada coluna para formar um par.',
          style: textos.bodySmall?.copyWith(color: context.cores.tintaSuave),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Coluna(
                rotulo: 'Situação',
                itens: [
                  for (final (i, item) in partida.esquerda.indexed)
                    _ItemPar(
                      chave: ValueKey('esquerda-$i'),
                      texto: item.texto,
                      ligado: partida.ligados.contains(item.conceito),
                      escolhido: partida.escolhaEsquerda == i,
                      tremer: _parQueTremeu?.$1 == i ? _tremidas : null,
                      aoTocar: () => _tocar(esquerda: i),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Coluna(
                rotulo: 'Conceito',
                itens: [
                  for (final (i, conceito) in partida.direita.indexed)
                    _ItemPar(
                      chave: ValueKey('direita-$i'),
                      texto: fase.conceitos[conceito].nome,
                      conceito: true,
                      ligado: partida.ligados.contains(conceito),
                      escolhido: partida.escolhaDireita == i,
                      tremer: _parQueTremeu?.$2 == i ? _tremidas : null,
                      aoTocar: () => _tocar(direita: i),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          child: switch ((partida.faseConcluida, _ultimoErro)) {
            (true, _) => AvisoDesafio(
              acerto: true,
              titulo: partida.ultimaFase
                  ? 'Todos os pares ligados!'
                  : 'Fase concluída!',
              texto: partida.errosNaFase == 0
                  ? 'Nenhum erro nesta fase.'
                  : partida.errosNaFase == 1
                  ? '1 tentativa errada nesta fase.'
                  : '${partida.errosNaFase} tentativas erradas nesta fase.',
            ),
            (false, final erro?) => AvisoDesafio(
              acerto: false,
              titulo: 'Ainda não',
              texto: erro.feedback,
            ),
            _ => const SizedBox.shrink(),
          },
        ),
        if (partida.faseConcluida) ...[
          const SizedBox(height: 16),
          botaoAvancar(
            fim: partida.ultimaFase,
            rotulo: 'Próxima fase',
            avancar: _proximaFase,
          ),
        ],
      ],
    );
  }
}

class _Coluna extends StatelessWidget {
  const _Coluna({required this.rotulo, required this.itens});

  final String rotulo;
  final List<Widget> itens;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(
          child: Text(
            rotulo.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: context.cores.tintaSuave,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ),
        for (final item in itens) ...[const SizedBox(height: 8), item],
      ],
    );
  }
}

class _ItemPar extends StatelessWidget {
  const _ItemPar({
    required this.chave,
    required this.texto,
    required this.ligado,
    required this.escolhido,
    required this.aoTocar,
    this.conceito = false,
    this.tremer,
  });

  final Key chave;
  final String texto;
  final bool ligado;
  final bool escolhido;
  final VoidCallback aoTocar;

  /// Itens da direita (conceitos) aparecem em destaque.
  final bool conceito;

  /// Muda a cada erro neste item, para tremer de novo. Nulo: não treme.
  final int? tremer;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final (fundo, borda, largura) = switch ((ligado, escolhido)) {
      (true, _) => (context.cores.verdeSuave, context.cores.destaque, 1.5),
      (false, true) => (
        context.cores.trofeuSuave,
        context.cores.trofeuEscuro,
        3.0,
      ),
      _ => (context.cores.cartao, context.cores.bordaSuave, 1.5),
    };
    final estado = ligado
        ? 'Ligado'
        : escolhido
        ? 'Selecionado'
        : null;

    return _Tremer(
      gatilho: tremer,
      child: Semantics(
        key: chave,
        button: !ligado,
        selected: escolhido,
        enabled: !ligado,
        label: estado == null ? texto : '$texto. $estado',
        excludeSemantics: true,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: fundo,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borda, width: largura),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: ligado ? null : aoTocar,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          texto,
                          style:
                              (conceito ? textos.titleSmall : textos.bodyMedium)
                                  ?.copyWith(
                                    fontWeight: conceito
                                        ? FontWeight.w800
                                        : FontWeight.w500,
                                    color: ligado
                                        ? context.cores.destaque
                                        : context.cores.tinta,
                                  ),
                        ),
                      ),
                      if (ligado)
                        Icon(
                          Icons.check_circle,
                          color: context.cores.destaque,
                          size: 20,
                        )
                      else if (escolhido)
                        Icon(
                          Icons.touch_app,
                          color: context.cores.trofeuTexto,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Balança o filho de lado quando [gatilho] muda.
class _Tremer extends StatefulWidget {
  const _Tremer({required this.gatilho, required this.child});

  final int? gatilho;
  final Widget child;

  @override
  State<_Tremer> createState() => _TremerState();
}

class _TremerState extends State<_Tremer> with SingleTickerProviderStateMixin {
  late final _controle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didUpdateWidget(_Tremer antigo) {
    super.didUpdateWidget(antigo);
    if (widget.gatilho != null && widget.gatilho != antigo.gatilho) {
      // Respeita quem pediu menos animação no sistema.
      if (MediaQuery.disableAnimationsOf(context)) return;
      _controle.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controle,
      child: widget.child,
      builder: (context, filho) {
        final t = _controle.value;
        final deslocamento = sin(t * pi * 6) * 8 * (1 - t);
        return Transform.translate(
          offset: Offset(deslocamento, 0),
          child: filho,
        );
      },
    );
  }
}
