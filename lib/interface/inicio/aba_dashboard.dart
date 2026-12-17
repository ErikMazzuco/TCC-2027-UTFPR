import 'package:material_ui/material_ui.dart';

import '../../dados/trilha_inicial.dart';
import '../../dominio/conta.dart';
import '../../dominio/desafio.dart';
import '../../dominio/modulo.dart';
import '../../dominio/progresso.dart';
import '../../dominio/quiz.dart';
import '../tema.dart';
import 'aba_trilha.dart' show bloqueioDoModulo;
import 'cartao_modulo.dart';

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
  final ValueChanged<Modulo> aoAbrirModulo;
  final ValueChanged<Licao> aoAbrirLicao;
  final void Function(Modulo modulo, QuizModulo quiz) aoAbrirQuiz;
  final void Function(Modulo modulo, DesafioPares desafio) aoAbrirDesafio;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    // O próximo passo vem do módulo em que a pessoa está (o 2 só depois da
    // aprovação no quiz do 1).
    final moduloPrincipal = trilhaInicial.moduloDaVez(
      concluidas,
      resultadosQuiz,
    );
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
              ),
              const SizedBox(height: 28),
              Divider(height: 1, color: context.cores.bordaSuave),
              const SizedBox(height: 20),
              _CabecalhoDaSecao(
                titulo: 'Sua trilha',
                descricao:
                    'Os módulos se abrem conforme você avança. Toque em um '
                    'para ver o objetivo e as lições.',
                acao: 'Ver trilha',
                aoTocarAcao: aoAbrirTrilha,
              ),
              const SizedBox(height: 14),
              for (final modulo in trilhaInicial) ...[
                CartaoModulo(
                  modulo: modulo,
                  concluidas: concluidas,
                  resultadoQuiz: modulo.quiz == null
                      ? null
                      : resultadosQuiz[modulo.quiz!.id],
                  bloqueadoPeloModulo: bloqueioDoModulo(modulo, resultadosQuiz),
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
                  color: context.cores.tintaSuave,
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
  });

  final ResumoProgresso resumo;
  final String rotuloAcaoPrincipal;
  final VoidCallback aoAcaoPrincipal;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cores.verdeSuave,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.route_outlined, color: context.cores.destaque),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Próximo passo',
                  style: textos.labelLarge?.copyWith(
                    color: context.cores.destaque,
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
              color: context.cores.tinta,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: aoAcaoPrincipal,
            child: Text(rotuloAcaoPrincipal),
          ),
        ],
      ),
    );
  }
}

/// Título de uma seção do Início, com uma linha de explicação e um atalho.
class _CabecalhoDaSecao extends StatelessWidget {
  const _CabecalhoDaSecao({
    required this.titulo,
    required this.descricao,
    required this.acao,
    required this.aoTocarAcao,
  });

  final String titulo;
  final String descricao;
  final String acao;
  final VoidCallback aoTocarAcao;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  titulo,
                  style: textos.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            TextButton(
              onPressed: aoTocarAcao,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(acao),
                  const SizedBox(width: 2),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              ),
            ),
          ],
        ),
        Text(
          descricao,
          style: textos.bodyMedium?.copyWith(color: context.cores.tintaSuave),
        ),
      ],
    );
  }
}
