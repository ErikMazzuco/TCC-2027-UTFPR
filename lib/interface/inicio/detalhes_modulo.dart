import 'package:material_ui/material_ui.dart';

import '../../dados/trilha_inicial.dart';
import '../../dominio/modulo.dart';
import '../../dominio/quiz.dart';
import '../icones_licao.dart';
import '../tema.dart';

/// Painel com o objetivo do módulo, o status de cada lição, o critério do quiz
/// e o aviso educativo previsto no TCC.
class DetalhesModulo extends StatelessWidget {
  const DetalhesModulo({
    super.key,
    required this.modulo,
    this.concluidas = const {},
    this.resultadoQuiz,
    this.liberado = true,
    this.moduloAnterior,
  });

  final Modulo modulo;
  final Set<String> concluidas;
  final ResultadoQuiz? resultadoQuiz;

  /// Falso enquanto o quiz do [moduloAnterior] não foi aprovado.
  final bool liberado;
  final Modulo? moduloAnterior;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final quiz = modulo.quiz;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Módulo ${modulo.numero}',
              style: textos.labelLarge?.copyWith(color: Cores.verde),
            ),
            const SizedBox(height: 4),
            Text(
              modulo.titulo,
              style: textos.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            Text(
              'Objetivo',
              style: textos.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(modulo.objetivo, style: textos.bodyLarge),
            if (!liberado && moduloAnterior != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Cores.fundo,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Cores.bordaSuave),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock_outline, color: Cores.tintaSuave),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Este módulo abre quando você for aprovado no quiz do '
                        'módulo ${moduloAnterior!.numero} '
                        '(${moduloAnterior!.titulo}).',
                        style: textos.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              'O que você vai ver',
              style: textos.titleSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            for (final licao in modulo.licoes) ...[
              Builder(
                builder: (_) {
                  final situacao = liberado
                      ? modulo.situacao(licao, concluidas)
                      : SituacaoLicao.bloqueada;
                  final feita = situacao == SituacaoLicao.concluida;
                  final atual = situacao == SituacaoLicao.atual;
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      feita ? Icons.check_circle : iconeDaLicao(licao.id),
                      color: feita || atual ? Cores.verde : Cores.tintaSuave,
                    ),
                    title: Text(
                      licao.titulo,
                      style: TextStyle(
                        fontWeight: atual ? FontWeight.w700 : FontWeight.w400,
                        color: feita || atual ? Cores.tinta : Cores.tintaSuave,
                      ),
                    ),
                    trailing: Text(
                      switch (situacao) {
                        SituacaoLicao.concluida => 'Concluída',
                        SituacaoLicao.atual => 'Atual',
                        SituacaoLicao.bloqueada => 'Bloqueada',
                      },
                      style: textos.labelSmall?.copyWith(
                        color: feita || atual ? Cores.verde : Cores.tintaSuave,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  );
                },
              ),
            ],
            if (modulo.desafio case final desafio?)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  concluidas.contains(desafio.id)
                      ? Icons.check_circle
                      : Icons.extension_outlined,
                  color: concluidas.contains(desafio.id)
                      ? Cores.verde
                      : Cores.tintaSuave,
                ),
                title: Text('Desafio: ${desafio.titulo}'),
                subtitle: Text(desafio.objetivo),
              ),
            if (quiz != null)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  (resultadoQuiz?.aprovado ?? false)
                      ? Icons.check_circle
                      : Icons.quiz_outlined,
                  color: (resultadoQuiz?.aprovado ?? false)
                      ? Cores.verde
                      : Cores.tintaSuave,
                ),
                title: Text(quiz.titulo),
                subtitle: Text(
                  'Critério de aprovação: mínimo de ${quiz.minimoAcertos} de '
                  '${quiz.totalPerguntas} acertos.',
                ),
                trailing: resultadoQuiz == null
                    ? null
                    : Text(
                        '${resultadoQuiz!.melhorAcertos}/${quiz.totalPerguntas}',
                        style: textos.labelSmall?.copyWith(
                          color: resultadoQuiz!.aprovado
                              ? Cores.verde
                              : Cores.tintaSuave,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Cores.verdeSuave,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, size: 18, color: Cores.verde),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      avisoEducativoTcc,
                      style: textos.bodySmall?.copyWith(
                        color: Cores.tinta,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
