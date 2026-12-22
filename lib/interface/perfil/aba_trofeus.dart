import 'package:material_ui/material_ui.dart';

import '../../dominio/conquista.dart';
import '../tema.dart';

/// Troféus em fileiras de quatro, uma por tipo. Cada troféu é só a bola com o
/// ícone (dourada quando ganho, cinza quando não); o toque mostra a missão e
/// quando ela foi cumprida.
class AbaTrofeus extends StatelessWidget {
  const AbaTrofeus({super.key, required this.obtidas});

  final Map<Conquista, DateTime> obtidas;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final total = Conquista.visiveis.length;
    final ganhos = Conquista.visiveis.where(obtidas.containsKey).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '$ganhos de $total conquistados',
          style: textos.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: total == 0 ? 0.0 : ganhos / total,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
          color: Cores.trofeu,
          backgroundColor: context.cores.bloqueado,
          semanticsLabel: '$ganhos de $total troféus conquistados',
        ),
        const SizedBox(height: 8),
        Text(
          'Toque em um troféu para ver a missão.',
          style: textos.bodySmall?.copyWith(color: context.cores.tintaSuave),
        ),
        for (final categoria in CategoriaConquista.values) ...[
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              categoria.titulo,
              style: textos.labelLarge?.copyWith(
                color: context.cores.tintaSuave,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final conquista in Conquista.daCategoria(categoria))
                Expanded(
                  child: Center(
                    child: BolaTrofeu(
                      conquista: conquista,
                      obtidaEm: obtidas[conquista],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Bola do troféu, em relevo como os botões da trilha.
class BolaTrofeu extends StatelessWidget {
  const BolaTrofeu({
    super.key,
    required this.conquista,
    required this.obtidaEm,
    this.tamanho = 64,
  });

  final Conquista conquista;
  final DateTime? obtidaEm;
  final double tamanho;

  bool get _ganho => obtidaEm != null;

  @override
  Widget build(BuildContext context) {
    final ganho = _ganho;
    final numero = _numero(conquista);

    return Semantics(
      button: true,
      label:
          '${conquista.titulo}, '
          '${ganho ? 'conquistado' : 'ainda não conquistado'}',
      hint: 'Ver a missão',
      excludeSemantics: true,
      child: Tooltip(
        message: conquista.titulo,
        excludeFromSemantics: true,
        child: Padding(
          // Espaço para o relevo de baixo não encostar na fileira seguinte.
          padding: const EdgeInsets.only(bottom: 4),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: ganho
                      ? context.cores.trofeuEscuro
                      : context.cores.bloqueadoEscuro,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: ganho ? Cores.trofeu : context.cores.bloqueado,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => _mostrarMissao(context),
                child: SizedBox.square(
                  dimension: tamanho,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        iconeDoTrofeu(conquista),
                        size: tamanho * 0.44,
                        color: ganho
                            ? Cores.sobreTrofeu
                            : context.cores.tintaSuave,
                      ),
                      if (numero != null)
                        Positioned(
                          right: tamanho * 0.14,
                          bottom: tamanho * 0.12,
                          child: _SeloNumero(numero, ganho: ganho),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _mostrarMissao(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: context.cores.cartao,
      builder: (contexto) {
        final textos = Theme.of(contexto).textTheme;
        final data = obtidaEm;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: IgnorePointer(
                    child: BolaTrofeu(
                      conquista: conquista,
                      obtidaEm: obtidaEm,
                      tamanho: 80,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  conquista.titulo,
                  textAlign: TextAlign.center,
                  style: textos.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  conquista.categoria?.titulo ?? '',
                  textAlign: TextAlign.center,
                  style: textos.labelMedium?.copyWith(
                    color: context.cores.tintaSuave,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  conquista.secreta ? 'Missão secreta' : 'Missão',
                  style: textos.labelLarge?.copyWith(
                    color: context.cores.destaque,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  conquista.comoGanhar,
                  textAlign: TextAlign.center,
                  style: textos.bodyLarge,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: data != null
                        ? context.cores.trofeuSuave
                        : context.cores.fundo,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    data != null
                        ? 'Conquistado em ${_dataCurta(data)}'
                        : 'Ainda não conquistado',
                    style: textos.labelLarge?.copyWith(
                      color: data != null
                          ? context.cores.tinta
                          : context.cores.tintaSuave,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Número que diferencia os troféus de uma mesma fileira.
  static String? _numero(Conquista conquista) => switch (conquista.categoria) {
    CategoriaConquista.chegada ||
    CategoriaConquista.modulos => '${conquista.modulo}',
    CategoriaConquista.quizzes => '${conquista.quizzes}',
    CategoriaConquista.jogos || null => null,
  };

  static String _dataCurta(DateTime data) =>
      '${data.day.toString().padLeft(2, '0')}/'
      '${data.month.toString().padLeft(2, '0')}/${data.year}';
}

class _SeloNumero extends StatelessWidget {
  const _SeloNumero(this.texto, {required this.ganho});

  final String texto;
  final bool ganho;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: ganho ? context.cores.tinta : context.cores.tintaSuave,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: context.cores.fundo,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}

/// Ícone de cada troféu: o mesmo dentro de uma fileira, com o número no selo.
IconData iconeDoTrofeu(Conquista conquista) => switch (conquista) {
  Conquista.conexoesCertas => Icons.extension,
  Conquista.jogoSecreto2 => Icons.accessibility,
  Conquista.jogoSecreto3 => Icons.style,
  _ when conquista.secreta => Icons.question_mark,
  _ => switch (conquista.categoria) {
    CategoriaConquista.chegada => Icons.flag,
    CategoriaConquista.quizzes => Icons.chat_bubble,
    CategoriaConquista.modulos => Icons.emoji_events,
    CategoriaConquista.jogos || null => Icons.star,
  },
};
