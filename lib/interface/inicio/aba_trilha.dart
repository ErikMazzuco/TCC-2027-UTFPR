import 'package:material_ui/material_ui.dart';

import '../../dados/trilha_inicial.dart';
import '../../dominio/desafio.dart';
import '../../dominio/modulo.dart';
import '../../dominio/quiz.dart';
import '../tema.dart';
import 'caminho_licoes.dart';
import 'cartao_modulo.dart';

/// Aba dedicada à trilha interativa de módulos, lições e quizzes.
/// Número do módulo cujo quiz falta aprovar para [modulo] abrir, ou nulo.
int? bloqueioDoModulo(
  Modulo modulo,
  Map<String, ResultadoQuiz> resultadosQuiz,
) {
  if (!modulo.disponivel || trilhaInicial.liberado(modulo, resultadosQuiz)) {
    return null;
  }
  return trilhaInicial.anteriorA(modulo)?.numero;
}

class AbaTrilha extends StatelessWidget {
  const AbaTrilha({
    super.key,
    required this.controladorRolagem,
    required this.concluidas,
    required this.resultadosQuiz,
    required this.chaveAtual,
    required this.aoAbrirModulo,
    required this.aoAbrirLicao,
    required this.aoAbrirQuiz,
    required this.aoAbrirDesafio,
    required this.aoTocarBloqueada,
  });

  final ScrollController controladorRolagem;
  final Set<String> concluidas;
  final Map<String, ResultadoQuiz> resultadosQuiz;
  final Key chaveAtual;
  final ValueChanged<Modulo> aoAbrirModulo;
  final ValueChanged<Licao> aoAbrirLicao;
  final void Function(Modulo modulo, QuizModulo quiz) aoAbrirQuiz;
  final void Function(Modulo modulo, DesafioPares desafio) aoAbrirDesafio;
  final ValueChanged<String> aoTocarBloqueada;

  @override
  Widget build(BuildContext context) {
    // A trilha rola até a parada da vez, que fica no módulo em que a pessoa
    // está; só ele recebe a chave.
    final daVez = trilhaInicial.moduloDaVez(concluidas, resultadosQuiz);

    return SingleChildScrollView(
      controller: controladorRolagem,
      padding: EdgeInsets.fromLTRB(24, 12, 24, 40 + margemDaBarra(context)),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final modulo in trilhaInicial) ...[
                CartaoModulo(
                  modulo: modulo,
                  concluidas: concluidas,
                  resultadoQuiz: modulo.quiz == null
                      ? null
                      : resultadosQuiz[modulo.quiz!.id],
                  bloqueadoPeloModulo: _bloqueadoPor(modulo),
                  aoTocar: modulo.disponivel
                      ? () => aoAbrirModulo(modulo)
                      : null,
                ),
                if (modulo.licoes.isNotEmpty)
                  CaminhoLicoes(
                    modulo: modulo,
                    concluidas: concluidas,
                    resultadoQuiz: modulo.quiz == null
                        ? null
                        : resultadosQuiz[modulo.quiz!.id],
                    chaveAtual: modulo == daVez ? chaveAtual : null,
                    motivoBloqueio: switch (_bloqueadoPor(modulo)) {
                      final anterior? =>
                        'Seja aprovado no quiz do módulo $anterior para abrir '
                            'este módulo.',
                      null => null,
                    },
                    aoAbrir: aoAbrirLicao,
                    aoAbrirQuiz: (quiz) => aoAbrirQuiz(modulo, quiz),
                    aoAbrirDesafio: (desafio) =>
                        aoAbrirDesafio(modulo, desafio),
                    aoTocarBloqueada: aoTocarBloqueada,
                  ),
              ],
              const SizedBox(height: 24),
              Text(
                avisoEducativoTcc,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.cores.tintaSuave, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int? _bloqueadoPor(Modulo modulo) => bloqueioDoModulo(modulo, resultadosQuiz);
}
