import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../dominio/desafio.dart';
import '../../dominio/modulo.dart';
import 'pecas_desafio.dart';

/// O que toda tela de jogo recebe da trilha.
abstract class TelaDesafio<D extends Desafio> extends StatefulWidget {
  const TelaDesafio({
    super.key,
    required this.modulo,
    required this.desafio,
    required this.aoConcluir,
    this.sorteio,
  });

  final Modulo modulo;
  final D desafio;

  /// Chamado a cada partida terminada, com o total de erros.
  final Future<void> Function(int erros) aoConcluir;

  /// Fixo nos testes, para a partida sair sempre igual.
  final Random? sorteio;
}

/// Casca comum dos jogos (#60): confirma a saída no meio da partida, salva no
/// fim e troca o jogo pelo resultado. Cada tela só cuida da própria partida.
abstract class EstadoDesafio<T extends TelaDesafio<Desafio>> extends State<T> {
  /// Rolagem do jogo. Volta ao topo a cada avanço, para a etapa nova aparecer
  /// inteira a quem tinha descido até o botão.
  final rolagem = ScrollController();

  bool _terminou = false;
  bool _salvando = false;

  /// Monta a partida, na abertura e em "Jogar de novo".
  void novaPartida();

  /// Já há progresso na partida, então sair agora o perde.
  bool get comecou;

  /// Erros da partida, entregues a [TelaDesafio.aoConcluir].
  int get erros;

  /// O que a pessoa fez, mostrado no resultado.
  String get resumo;
  String get elogioSemErros;

  /// Identificadores das lições que vale revisar.
  Iterable<String> get licoesParaRevisar;

  Widget construirJogo(BuildContext context);

  /// Botão para a próxima etapa ou, na última, para o resultado.
  Widget botaoAvancar({
    required bool fim,
    required String rotulo,
    required VoidCallback avancar,
  }) {
    return FilledButton.icon(
      onPressed: _salvando
          ? null
          : fim
          ? _finalizar
          : () => _avancar(avancar),
      icon: Icon(fim ? Icons.flag : Icons.arrow_forward),
      label: Text(fim ? 'Ver resultado' : rotulo),
    );
  }

  @override
  void initState() {
    super.initState();
    novaPartida();
  }

  @override
  void dispose() {
    rolagem.dispose();
    super.dispose();
  }

  void _avancar(VoidCallback avancar) {
    setState(avancar);
    if (rolagem.hasClients) rolagem.jumpTo(0);
  }

  Future<void> _finalizar() async {
    setState(() => _salvando = true);
    try {
      await widget.aoConcluir(erros);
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
    novaPartida();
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
      canPop: _terminou || !comecou,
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
              child: _terminou
                  ? ResultadoDesafio(
                      desafio: widget.desafio,
                      resumo: resumo,
                      elogioSemErros: elogioSemErros,
                      revisar: licoesParaRevisar
                          .map(widget.modulo.buscarLicao)
                          .nonNulls
                          .toList(),
                      aoJogarDeNovo: _jogarDeNovo,
                    )
                  : construirJogo(context),
            ),
          ),
        ),
      ),
    );
  }
}
