import 'package:material_ui/material_ui.dart';

import '../../dominio/progresso.dart';
import '../tema.dart';

/// Painel de progresso individual exibido no topo da trilha.
///
/// Prioriza a autoexploração e o acompanhamento do próprio avanço, sem
/// rankings ou comparações sociais punitivas (Seções 2.1.3 e 2.1.4 do TCC).
class PainelProgresso extends StatelessWidget {
  const PainelProgresso({
    super.key,
    required this.resumo,
    this.aoAbrirTrofeus,
  });

  final ResumoProgresso resumo;
  final VoidCallback? aoAbrirTrofeus;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final nivel = resumo.nivel;
    final faltam = resumo.pontosFaltantesProximoNivel;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Cores.cartao,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Cores.bordaSuave),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Cores.verdeSuave,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'Nível ${nivel.numero}',
                  style: textos.labelMedium?.copyWith(
                    color: Cores.verde,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${resumo.pontos} pts',
                style: textos.labelLarge?.copyWith(
                  color: Cores.verde,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            nivel.titulo,
            style: textos.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: Cores.tinta,
            ),
          ),
          const SizedBox(height: 10),
          TweenAnimationBuilder(
            tween: Tween(end: resumo.progressoNoNivel),
            duration: const Duration(milliseconds: 500),
            builder: (_, valor, _) => LinearProgressIndicator(
              value: valor,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: Cores.verde,
              backgroundColor: Cores.verdeSuave,
              semanticsLabel:
                  'Progresso no nível ${nivel.numero}: ${nivel.titulo}',
            ),
          ),
          const SizedBox(height: 6),
          Text(
            faltam > 0
                ? 'Faltam $faltam pts para o nível ${nivel.numero + 1}'
                : nivel.descricao,
            style: textos.bodySmall?.copyWith(color: Cores.tintaSuave),
          ),
          const SizedBox(height: 12),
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
                aoTocar: aoAbrirTrofeus,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricaChip extends StatelessWidget {
  const _MetricaChip({
    required this.icone,
    required this.texto,
    this.aoTocar,
  });

  final IconData icone;
  final String texto;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final conteudo = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icone, size: 16, color: Cores.verde),
          const SizedBox(width: 6),
          Text(
            texto,
            style: textos.labelMedium?.copyWith(
              color: Cores.tinta,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );

    return Material(
      color: Cores.fundo,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: aoTocar == null
          ? conteudo
          : InkWell(onTap: aoTocar, child: conteudo),
    );
  }
}
