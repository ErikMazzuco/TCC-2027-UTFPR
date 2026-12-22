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
    required this.feito,
    required this.erros,
    required this.elogioSemErros,
    required this.revisar,
    required this.aoJogarDeNovo,
  });

  final Desafio desafio;

  /// Começo da frase do resultado, como "Você ligou os 15 pares".
  final String feito;
  final int erros;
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
        Text(
          '$feito ${switch (erros) {
            0 => 'sem nenhum erro.',
            1 => 'com 1 tentativa errada.',
            _ => 'com $erros tentativas erradas.',
          }}',
          textAlign: TextAlign.center,
          style: textos.bodyLarge,
        ),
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
