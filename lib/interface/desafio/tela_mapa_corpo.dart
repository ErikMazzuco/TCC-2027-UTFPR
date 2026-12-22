import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../dominio/mapa_corpo.dart';
import '../../dominio/modulo.dart';
import '../tema.dart';
import 'desenho_corpo.dart';
import 'pecas_desafio.dart';

/// Desafio "Mapa do corpo" (#57): a pergunta em cima, o boneco de frente e de
/// costas no meio e o retorno embaixo, sempre à vista.
class TelaMapaCorpo extends StatefulWidget {
  const TelaMapaCorpo({
    super.key,
    required this.modulo,
    required this.desafio,
    required this.aoConcluir,
    this.sorteio,
  });

  final Modulo modulo;
  final DesafioMapa desafio;

  /// Chamado a cada partida terminada, com o total de erros.
  final Future<void> Function(int erros) aoConcluir;

  /// Fixo nos testes, para as perguntas saírem sempre iguais.
  final Random? sorteio;

  @override
  State<TelaMapaCorpo> createState() => _TelaMapaCorpoState();
}

class _TelaMapaCorpoState extends State<TelaMapaCorpo> {
  late PartidaMapa _partida = _novaPartida();
  final _rolagem = ScrollController();
  bool _listaAberta = false;
  bool _terminou = false;
  bool _salvando = false;

  PartidaMapa _novaPartida() =>
      PartidaMapa(widget.desafio, sorteio: widget.sorteio);

  bool get _emAndamento => !_terminou && _partida.respondidas > 0;

  @override
  void dispose() {
    _rolagem.dispose();
    super.dispose();
  }

  void _avancar() {
    setState(_partida.avancar);
    // A pergunta nova fica no topo; quem rolou até a lista volta a vê-la.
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
              child: _terminou ? _resultado() : _jogo(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _resultado() => ResultadoDesafio(
    desafio: widget.desafio,
    resumo: resumoComErros(
      'Você achou os ${_partida.total} músculos',
      _partida.erros,
    ),
    elogioSemErros:
        'Você já sabe onde ficam os grupos musculares e o que cada um faz.',
    revisar: _partida.licoesParaRevisar
        .map(widget.modulo.buscarLicao)
        .nonNulls
        .toList(),
    aoJogarDeNovo: _jogarDeNovo,
  );

  Widget _jogo(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _pergunta(context, limites.maxHeight)),
          // Com letra grande, o retorno rola em vez de esconder o boneco.
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: limites.maxHeight * 0.45),
            child: SingleChildScrollView(child: _retorno()),
          ),
        ],
      ),
    );
  }

  Widget _pergunta(BuildContext context, double altura) {
    final textos = Theme.of(context).textTheme;
    final partida = _partida;
    final certo = partida.respondida ? partida.pergunta.musculo : null;
    final leitorDeTela = MediaQuery.accessibleNavigationOf(context);
    final pelaLista = _listaAberta || leitorDeTela;

    return ListView(
      controller: _rolagem,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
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
          value: partida.respondidas / partida.total,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          backgroundColor: context.cores.bloqueado,
          semanticsLabel:
              'Progresso do desafio: ${partida.respondidas} de '
              '${partida.total} perguntas',
        ),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          child: Text(
            partida.pergunta.enunciado,
            style: textos.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 12),
        if (pelaLista)
          _lista()
        else
          SizedBox(
            height: (altura * 0.58).clamp(260.0, 420.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final vista in VistaCorpo.values)
                  Flexible(
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: BonecoCorpo(
                              key: ValueKey(vista),
                              vista: vista,
                              certo: certo,
                              errado: partida.ultimoErrado,
                              aoTocar: _tocar,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        ExcludeSemantics(
                          child: Text(
                            vista.rotulo,
                            style: textos.labelMedium?.copyWith(
                              color: context.cores.tintaSuave,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        if (!leitorDeTela)
          Center(
            child: TextButton.icon(
              onPressed: () => setState(() => _listaAberta = !_listaAberta),
              icon: Icon(pelaLista ? Icons.accessibility : Icons.list),
              label: Text(
                pelaLista ? 'Responder no boneco' : 'Responder pela lista',
              ),
            ),
          ),
      ],
    );
  }

  /// O mesmo jogo sem o boneco, para teclado e leitor de tela: escolhe-se
  /// pelo lugar do corpo, sem ler o nome do músculo.
  Widget _lista() => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final musculo in Musculo.values)
        ActionChip(
          label: Text(widget.desafio.musculos[musculo]!.lugar),
          onPressed: _partida.respondida ? null : () => _tocar(musculo),
        ),
    ],
  );

  void _tocar(Musculo musculo) {
    if (_partida.respondida) return;
    setState(() => _partida.tocar(musculo));
  }

  Widget _retorno() {
    final partida = _partida;
    final ficha = partida.resposta;
    final erro = partida.feedbackDoErro;
    if (!partida.respondida && erro == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: partida.respondida
                ? AvisoDesafio(
                    acerto: true,
                    titulo:
                        'Isso! ${ficha.nome[0].toUpperCase()}'
                        '${ficha.nome.substring(1)}',
                    texto: '${ficha.lugar}. ${ficha.explicacao}',
                  )
                : AvisoDesafio(
                    acerto: false,
                    titulo: 'Ainda não',
                    texto: [erro!, ?partida.dica].join(' '),
                  ),
          ),
          if (partida.respondida) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _salvando
                  ? null
                  : partida.ultimaPergunta
                  ? _finalizar
                  : _avancar,
              icon: Icon(
                partida.ultimaPergunta ? Icons.flag : Icons.arrow_forward,
              ),
              label: Text(
                partida.ultimaPergunta ? 'Ver resultado' : 'Próxima pergunta',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
