import 'package:material_ui/material_ui.dart';

import '../../dominio/modulo.dart';
import '../../dominio/quiz.dart';
import '../tema.dart';

/// Placa do módulo na trilha. Verde quando aberto, cinza quando ainda não
/// foi lançado ou espera a aprovação no quiz do módulo anterior.
class CartaoModulo extends StatelessWidget {
  const CartaoModulo({
    super.key,
    required this.modulo,
    this.concluidas = const {},
    this.resultadoQuiz,
    this.aoTocar,
    this.bloqueadoPeloModulo,
  });

  final Modulo modulo;
  final Set<String> concluidas;
  final ResultadoQuiz? resultadoQuiz;

  /// Número do módulo cujo quiz ainda precisa ser aprovado para este abrir.
  /// Nulo quando o módulo já está aberto.
  final int? bloqueadoPeloModulo;

  /// Nulo quando o módulo ainda não está disponível.
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final bloqueadoPor = bloqueadoPeloModulo;
    final disponivel = modulo.disponivel && bloqueadoPor == null;
    final tinta = disponivel ? Colors.white : context.cores.tintaSuave;
    final borda = BorderRadius.circular(22);
    final feitas = modulo.licoesFeitas(concluidas);
    final quizAprovado = resultadoQuiz?.aprovado ?? false;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borda,
        // Sombra sólida: dá a aparência de botão em relevo.
        boxShadow: [
          BoxShadow(
            color: disponivel
                ? context.cores.verdeEscuro
                : context.cores.bloqueadoEscuro,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: disponivel ? Cores.verde : context.cores.bloqueado,
        borderRadius: borda,
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: true,
          enabled: aoTocar != null,
          hint: aoTocar != null
              ? 'Ver objetivo e lista de lições do módulo'
              : null,
          child: InkWell(
            onTap: aoTocar,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Módulo ${modulo.numero}',
                              style: textos.labelLarge?.copyWith(color: tinta),
                            ),
                            Text(
                              modulo.titulo,
                              style: textos.titleLarge?.copyWith(
                                color: tinta,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        disponivel
                            ? (quizAprovado
                                  ? Icons.verified_outlined
                                  : Icons.info_outline)
                            : Icons.lock_outline,
                        color: tinta,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (disponivel) ...[
                    TweenAnimationBuilder(
                      tween: Tween(end: modulo.progressoLicoes(concluidas)),
                      duration: const Duration(milliseconds: 600),
                      builder: (_, valor, _) => ExcludeSemantics(
                        child: LinearProgressIndicator(
                          value: valor,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(5),
                          color: Cores.trofeu,
                          backgroundColor: context.cores.verdeEscuro,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '$feitas de ${modulo.licoes.length} lições concluídas',
                          style: textos.bodyMedium?.copyWith(color: tinta),
                        ),
                        if (quizAprovado && resultadoQuiz != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Cores.trofeu,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Quiz ${resultadoQuiz!.melhorAcertos}/${resultadoQuiz!.totalPerguntas}',
                              style: textos.labelSmall?.copyWith(
                                color: Cores.sobreTrofeu,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ] else
                    Text(
                      bloqueadoPor != null
                          ? 'Abre com a aprovação no quiz do módulo $bloqueadoPor'
                          : 'Lança em breve',
                      style: textos.bodyMedium?.copyWith(color: tinta),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
