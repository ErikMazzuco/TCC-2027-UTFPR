import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../dominio/desafio.dart';
import '../../dominio/modulo.dart';
import '../tema.dart';

/// Desafio "Ligue os pares" (#25): duas colunas, toca-se um item de cada lado.
///
/// Sem cronômetro e sem vidas. O par errado treme, e aparece o que o conceito
/// escolhido significa. Certo e errado nunca dependem só da cor: há ícone,
/// texto e anúncio para o leitor de tela.
class TelaDesafio extends StatefulWidget {
  const TelaDesafio({
    super.key,
    required this.modulo,
    required this.desafio,
    required this.aoConcluir,
    this.sorteio,
  });

  final Modulo modulo;
  final DesafioPares desafio;

  /// Chamado a cada partida terminada, com o total de erros.
  final Future<void> Function(int erros) aoConcluir;

  /// Fixo nos testes, para o tabuleiro sair sempre igual.
  final Random? sorteio;

  @override
  State<TelaDesafio> createState() => _TelaDesafioState();
}

class _TelaDesafioState extends State<TelaDesafio> {
  late PartidaPares _partida = _novaPartida();

  /// Mensagem da última jogada errada, com o par que tremeu.
  Errou? _ultimoErro;
  (int, int)? _parQueTremeu;
  int _tremidas = 0;

  bool _terminou = false;
  bool _salvando = false;

  PartidaPares _novaPartida() =>
      PartidaPares(widget.desafio, sorteio: widget.sorteio);

  bool get _emAndamento =>
      !_terminou && (_partida.indiceFase > 0 || _partida.ligados.isNotEmpty);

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
    setState(() {
      _partida.avancar();
      _ultimoErro = null;
      _parQueTremeu = null;
    });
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

  void _jogarDeNovo() {
    setState(() {
      _partida = _novaPartida();
      _terminou = false;
      _ultimoErro = null;
      _parQueTremeu = null;
    });
  }

  Future<void> _confirmarSaida() async {
    final sair = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair do desafio?'),
        content: const Text(
          'Os pares desta partida não ficam salvos. Ao voltar, o desafio '
          'recomeça.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continuar jogando'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (sair == true && mounted) Navigator.of(context).pop(_terminou);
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
              child: _terminou ? _resultado(context) : _tabuleiro(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabuleiro(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final partida = _partida;
    final fase = partida.fase;
    final feitos = [
      for (var i = 0; i < partida.indiceFase; i++)
        widget.desafio.fases[i].conceitos.length,
    ].fold(0, (a, b) => a + b);
    final ligadosAgora = feitos + partida.ligados.length;
    final total = widget.desafio.totalPares;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text(
          'Fase ${partida.indiceFase + 1} de ${widget.desafio.fases.length} · '
          '${fase.titulo}',
          style: textos.labelLarge?.copyWith(
            color: context.cores.destaque,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: ligadosAgora / total,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          backgroundColor: context.cores.bloqueado,
          semanticsLabel: 'Progresso do desafio: $ligadosAgora de $total pares',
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
            (true, _) => _Aviso(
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
            (false, final erro?) => _Aviso(
              acerto: false,
              titulo: 'Ainda não',
              texto: erro.feedback,
            ),
            _ => const SizedBox.shrink(),
          },
        ),
        if (partida.faseConcluida) ...[
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _salvando
                ? null
                : partida.ultimaFase
                ? _finalizar
                : _proximaFase,
            icon: Icon(partida.ultimaFase ? Icons.flag : Icons.arrow_forward),
            label: Text(partida.ultimaFase ? 'Ver resultado' : 'Próxima fase'),
          ),
        ],
      ],
    );
  }

  Widget _resultado(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final erros = _partida.erros;
    final revisar = [
      for (final (i, fase) in widget.desafio.fases.indexed)
        if (_partida.errosPorFase[i] > 0)
          widget.modulo.buscarLicao(fase.licaoId),
    ].nonNulls.toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      children: [
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Cores.trofeu,
              boxShadow: [
                BoxShadow(
                  color: context.cores.trofeuEscuro,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(
              Icons.extension,
              size: 48,
              color: Cores.sobreTrofeu,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Desafio concluído!',
          textAlign: TextAlign.center,
          style: textos.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          'Você ligou os ${widget.desafio.totalPares} pares '
          '${switch (erros) {
            0 => 'sem nenhum erro.',
            1 => 'com 1 tentativa errada.',
            _ => 'com $erros tentativas erradas.',
          }}',
          textAlign: TextAlign.center,
          style: textos.bodyLarge,
        ),
        const SizedBox(height: 20),
        if (revisar.isEmpty)
          const _Aviso(
            acerto: true,
            titulo: 'Conceitos na ponta da língua',
            texto:
                'Você já reconhece os conceitos do módulo no dia a dia. O '
                'quiz é o próximo passo.',
          )
        else ...[
          Text(
            'Os erros mostram o que vale revisar:',
            style: textos.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          for (final licao in revisar)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.menu_book, color: context.cores.revisaoTinta),
              title: Text(licao.titulo),
              subtitle: licao.pontoChave == null
                  ? null
                  : Text(licao.pontoChave!),
            ),
        ],
        const SizedBox(height: 8),
        Text(
          'Fonte: ${widget.desafio.fonte}',
          style: textos.bodySmall?.copyWith(color: context.cores.tintaSuave),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Voltar para a trilha'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _jogarDeNovo,
          icon: const Icon(Icons.replay),
          label: const Text('Jogar de novo'),
        ),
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

class _Aviso extends StatelessWidget {
  const _Aviso({
    required this.acerto,
    required this.titulo,
    required this.texto,
  });

  final bool acerto;
  final String titulo;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final destaque = acerto
        ? context.cores.destaque
        : context.cores.revisaoTinta;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: acerto ? context.cores.verdeSuave : context.cores.revisaoFundo,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(acerto ? Icons.check_circle : Icons.info, color: destaque),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: textos.titleSmall?.copyWith(
                    color: destaque,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(texto, style: textos.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
