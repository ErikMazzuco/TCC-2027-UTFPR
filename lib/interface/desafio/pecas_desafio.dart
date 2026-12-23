import 'package:material_ui/material_ui.dart';

import '../../dominio/desafio.dart';
import '../../dominio/modulo.dart';
import '../icones_licao.dart';
import '../tema.dart';

/// Pergunta antes de sair no meio de uma partida, que não fica salva.
Future<bool> confirmarSaidaDoDesafio(BuildContext context) async {
  final sair = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Sair do desafio?'),
      content: const Text(
        'Esta partida não fica salva. Ao voltar, o desafio recomeça.',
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
  return sair ?? false;
}

/// Frase do resultado nos jogos em que cada toque errado conta.
String resumoComErros(String feito, int erros) => switch (erros) {
  0 => '$feito sem nenhum erro.',
  1 => '$feito com 1 tentativa errada.',
  _ => '$feito com $erros tentativas erradas.',
};

/// Fase atual e barra de progresso, no topo de todo jogo.
class CabecalhoFase extends StatelessWidget {
  const CabecalhoFase({
    super.key,
    required this.indice,
    required this.fases,
    required this.titulo,
    required this.feitos,
    required this.total,
    required this.unidade,
  });

  /// Posição da fase, a partir de zero.
  final int indice;
  final int fases;
  final String titulo;

  final int feitos;
  final int total;

  /// O que a barra conta, no plural: "pares", "perguntas".
  final String unidade;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Fase ${indice + 1} de $fases · $titulo',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: context.cores.destaque,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: feitos / total,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          backgroundColor: context.cores.bloqueado,
          semanticsLabel: 'Progresso do desafio: $feitos de $total $unidade',
        ),
      ],
    );
  }
}

/// Jogo em cima e retorno da jogada embaixo, sempre à vista.
class JogoComRetorno extends StatelessWidget {
  const JogoComRetorno({super.key, required this.jogo, this.aviso, this.botao});

  /// Recebe a altura livre da tela.
  final Widget Function(BuildContext context, double altura) jogo;

  /// Nulo enquanto não há jogada para comentar.
  final AvisoDesafio? aviso;

  /// Aparece abaixo do aviso, quando dá para ir adiante.
  final Widget? botao;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, limites) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: jogo(context, limites.maxHeight)),
          if (aviso case final aviso?)
            // Com letra grande, o retorno rola em vez de esconder o jogo.
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: limites.maxHeight * 0.45),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(liveRegion: true, child: aviso),
                    if (botao case final botao?) ...[
                      const SizedBox(height: 12),
                      botao,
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

/// Retorno de uma jogada. Certo e errado nunca dependem só da cor: há ícone e
/// texto.
class AvisoDesafio extends StatelessWidget {
  const AvisoDesafio({
    super.key,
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

/// Fim de partida, igual em todos os desafios: o que a pessoa fez, o que vale
/// revisar e a fonte do conteúdo.
class ResultadoDesafio extends StatelessWidget {
  const ResultadoDesafio({
    super.key,
    required this.desafio,
    required this.resumo,
    required this.elogioSemErros,
    required this.revisar,
    required this.aoJogarDeNovo,
  });

  final Desafio desafio;

  /// O que a pessoa fez na partida.
  final String resumo;
  final String elogioSemErros;
  final List<Licao> revisar;
  final VoidCallback aoJogarDeNovo;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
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
            child: Icon(
              iconeDoDesafio(desafio),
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
        Text(resumo, textAlign: TextAlign.center, style: textos.bodyLarge),
        const SizedBox(height: 20),
        if (revisar.isEmpty)
          AvisoDesafio(
            acerto: true,
            titulo: 'Conceitos na ponta da língua',
            texto: elogioSemErros,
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
          'Fonte: ${desafio.fonte}',
          style: textos.bodySmall?.copyWith(color: context.cores.tintaSuave),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Voltar para a trilha'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: aoJogarDeNovo,
          icon: const Icon(Icons.replay),
          label: const Text('Jogar de novo'),
        ),
      ],
    );
  }
}
