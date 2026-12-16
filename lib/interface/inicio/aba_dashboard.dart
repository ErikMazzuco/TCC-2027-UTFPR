import 'package:material_ui/material_ui.dart';

import '../../dados/trilha_inicial.dart';
import '../../dominio/conta.dart';
import '../../dominio/desafio.dart';
import '../../dominio/modulo.dart';
import '../../dominio/progresso.dart';
import '../../dominio/quiz.dart';
import '../tema.dart';
import 'cartao_modulo.dart';
import 'painel_progresso.dart';

/// Página inicial (Dashboard) separada da trilha detalhada, dando visão geral
/// do progresso individual e ponto de partida/retorno claro (Seção 3.2.4 do
/// TCC e Heurística #3 de Nielsen).
class AbaDashboard extends StatelessWidget {
  const AbaDashboard({
    super.key,
    required this.conta,
    required this.resumo,
    required this.concluidas,
    required this.resultadosQuiz,
    required this.aoAbrirTrilha,
    required this.aoAbrirTrofeus,
    required this.aoAbrirModulo,
    required this.aoAbrirLicao,
    required this.aoAbrirQuiz,
    required this.aoAbrirDesafio,
  });

  final Conta conta;
  final ResumoProgresso resumo;
  final Set<String> concluidas;
  final Map<String, ResultadoQuiz> resultadosQuiz;
  final VoidCallback aoAbrirTrilha;
  final VoidCallback aoAbrirTrofeus;
  final ValueChanged<Modulo> aoAbrirModulo;
  final ValueChanged<Licao> aoAbrirLicao;
  final void Function(Modulo modulo, QuizModulo quiz) aoAbrirQuiz;
  final void Function(Modulo modulo, DesafioPares desafio) aoAbrirDesafio;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final moduloPrincipal = trilhaInicial.first;
    final proximaLicao = moduloPrincipal.licaoAtual(concluidas);
    final quiz = moduloPrincipal.quiz;
    final resultadoQuiz = quiz == null ? null : resultadosQuiz[quiz.id];
    final quizLiberado =
        quiz != null &&
        moduloPrincipal.situacaoQuiz(concluidas, resultadoQuiz) !=
            SituacaoLicao.bloqueada;
    // O desafio vem antes do quiz, como no próximo passo do resumo.
    final desafio = moduloPrincipal.desafio;
    final desafioDaVez =
        desafio != null &&
        moduloPrincipal.situacaoDesafio(concluidas) == SituacaoLicao.atual &&
        !(resultadoQuiz?.aprovado ?? false);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 12, 24, 32 + margemDaBarra(context)),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Olá, ${conta.primeiroNome}!',
                style: textos.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Acompanhe sua evolução e escolha por onde continuar.',
                style: textos.bodyMedium?.copyWith(color: Cores.tintaSuave),
              ),
              const SizedBox(height: 16),
              PainelProgresso(resumo: resumo, aoAbrirTrofeus: aoAbrirTrofeus),
              const SizedBox(height: 16),
              _CartaoContinuar(
                resumo: resumo,
                rotuloAcaoPrincipal: proximaLicao != null
                    ? (concluidas.isEmpty
                          ? 'Começar primeira lição'
                          : 'Continuar lição')
                    : desafioDaVez
                    ? 'Jogar o desafio'
                    : (quizLiberado
                          ? ((resultadoQuiz?.aprovado ?? false)
                                ? 'Refazer quiz do módulo'
                                : 'Responder quiz agora')
                          : 'Abrir trilha'),
                aoAcaoPrincipal: () {
                  if (proximaLicao != null) {
                    aoAbrirLicao(proximaLicao);
                  } else if (desafioDaVez) {
                    aoAbrirDesafio(moduloPrincipal, desafio);
                  } else if (quizLiberado) {
                    aoAbrirQuiz(moduloPrincipal, quiz);
                  } else {
                    aoAbrirTrilha();
                  }
                },
                aoAbrirTrilha: aoAbrirTrilha,
              ),
              const SizedBox(height: 24),
              Text(
                'Módulos da trilha',
                style: textos.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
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
                const SizedBox(height: 16),
              ],
              const SizedBox(height: 8),
              Text(
                avisoEducativoTcc,
                textAlign: TextAlign.center,
                style: textos.bodySmall?.copyWith(
                  color: Cores.tintaSuave,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartaoContinuar extends StatelessWidget {
  const _CartaoContinuar({
    required this.resumo,
    required this.rotuloAcaoPrincipal,
    required this.aoAcaoPrincipal,
    required this.aoAbrirTrilha,
  });

  final ResumoProgresso resumo;
  final String rotuloAcaoPrincipal;
  final VoidCallback aoAcaoPrincipal;
  final VoidCallback aoAbrirTrilha;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Cores.verdeSuave,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.route_outlined, color: Cores.verde),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Próximo passo',
                  style: textos.labelLarge?.copyWith(
                    color: Cores.verde,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            resumo.proximoPasso,
            style: textos.bodyLarge?.copyWith(
              color: Cores.tinta,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: aoAcaoPrincipal,
            child: Text(rotuloAcaoPrincipal),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: aoAbrirTrilha,
            child: const Text('Ver trilha completa'),
          ),
        ],
      ),
    );
  }
}
