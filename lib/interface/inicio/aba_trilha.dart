import 'package:material_ui/material_ui.dart';

import '../../dados/trilha_inicial.dart';
import '../../dominio/desafio.dart';
import '../../dominio/modulo.dart';
import '../../dominio/quiz.dart';
import '../tema.dart';
import 'caminho_licoes.dart';
import 'cartao_modulo.dart';

/// Aba dedicada à trilha interativa de módulos, lições e quizzes.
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
                    chaveAtual: chaveAtual,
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
                    ?.copyWith(color: Cores.tintaSuave, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
