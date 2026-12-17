import 'package:material_ui/material_ui.dart';

import '../../dominio/progresso.dart';
import '../tema.dart';

/// Selo de nível mostrado no topo do Início, ao lado da foto do perfil.
///
/// Mostra só o essencial (o nível) e abre os detalhes ao toque, para o
/// Início ficar com o foco no próximo passo. Prioriza o acompanhamento do
/// próprio avanço, sem rankings ou comparações (Seções 2.1.3 e 2.1.4 do TCC).
class SeloNivel extends StatelessWidget {
  const SeloNivel({super.key, required this.resumo, this.aoAbrirTrofeus});

  final ResumoProgresso resumo;
  final VoidCallback? aoAbrirTrofeus;

  @override
  Widget build(BuildContext context) {
    final nivel = resumo.nivel;

    return Tooltip(
      message: 'Ver seu nível',
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label:
            'Nível ${nivel.numero}, ${nivel.titulo}, '
            '${resumo.pontos} pontos. Ver detalhes',
        excludeSemantics: true,
        child: Material(
          color: context.cores.verdeSuave,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => mostrarDetalhesDoNivel(
              context,
              resumo: resumo,
              aoAbrirTrofeus: aoAbrirTrofeus,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 4, 12, 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _AnelDoNivel(resumo: resumo),
                    const SizedBox(width: 8),
                    Text(
                      'Nível ${nivel.numero}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: context.cores.destaque,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Anel com o avanço dentro do nível atual e uma estrela no centro.
class _AnelDoNivel extends StatelessWidget {
  const _AnelDoNivel({required this.resumo});

  final ResumoProgresso resumo;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 28,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder(
            tween: Tween(end: resumo.progressoNoNivel),
            duration: const Duration(milliseconds: 500),
            builder: (_, valor, _) => CircularProgressIndicator(
              value: valor,
              strokeWidth: 3,
              color: context.cores.destaque,
              backgroundColor: context.cores.cartao,
            ),
          ),
          Icon(Icons.star_rounded, size: 16, color: context.cores.destaque),
        ],
      ),
    );
  }
}

/// Detalhes do nível numa folha que sobe da parte de baixo: título, barra de
/// avanço, quanto falta para o próximo nível e o resumo do que já foi feito.
Future<void> mostrarDetalhesDoNivel(
  BuildContext context, {
  required ResumoProgresso resumo,
  VoidCallback? aoAbrirTrofeus,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: context.cores.cartao,
    builder: (contexto) {
      final textos = Theme.of(contexto).textTheme;
      final nivel = resumo.nivel;
      final faltam = resumo.pontosFaltantesProximoNivel;

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Nível ${nivel.numero} · ${resumo.pontos} pts',
                style: textos.labelLarge?.copyWith(
                  color: context.cores.destaque,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                nivel.titulo,
                style: textos.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: context.cores.tinta,
                ),
              ),
              const SizedBox(height: 14),
              LinearProgressIndicator(
                value: resumo.progressoNoNivel,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                color: context.cores.destaque,
                backgroundColor: context.cores.verdeSuave,
                semanticsLabel:
                    'Progresso no nível ${nivel.numero}: ${nivel.titulo}',
              ),
              const SizedBox(height: 6),
              Text(
                faltam > 0
                    ? 'Faltam $faltam pts para o nível ${nivel.numero + 1}'
                    : nivel.descricao,
                style: textos.bodySmall?.copyWith(
                  color: context.cores.tintaSuave,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetricaChip(
                    icone: Icons.menu_book_outlined,
                    texto:
                        '${resumo.licoesConcluidas}/${resumo.totalLicoesDisponiveis} lições',
                  ),
                  _MetricaChip(
                    icone: Icons.quiz_outlined,
                    texto:
                        '${resumo.quizzesAprovados}/${resumo.totalQuizzesDisponiveis} quiz',
                  ),
                  _MetricaChip(
                    icone: Icons.emoji_events_outlined,
                    texto:
                        '${resumo.trofeusConquistados}/${resumo.totalTrofeus} troféus',
                    aoTocar: aoAbrirTrofeus == null
                        ? null
                        : () {
                            Navigator.of(contexto).pop();
                            aoAbrirTrofeus();
                          },
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _MetricaChip extends StatelessWidget {
  const _MetricaChip({required this.icone, required this.texto, this.aoTocar});

  final IconData icone;
  final String texto;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final conteudo = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 16, color: context.cores.destaque),
          const SizedBox(width: 6),
          Text(
            texto,
            style: textos.labelMedium?.copyWith(
              color: context.cores.tinta,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (aoTocar != null) ...[
            const SizedBox(width: 2),
            Icon(Icons.chevron_right, size: 16, color: context.cores.destaque),
          ],
        ],
      ),
    );

    return Material(
      color: context.cores.fundo,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: aoTocar == null
          ? conteudo
          : InkWell(onTap: aoTocar, child: conteudo),
    );
  }
}
