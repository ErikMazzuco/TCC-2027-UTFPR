import 'package:material_ui/material_ui.dart';

import '../../dominio/conquista.dart';
import '../tema.dart';

class AbaTrofeus extends StatelessWidget {
  const AbaTrofeus({super.key, required this.obtidas});

  final Map<Conquista, DateTime> obtidas;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final total = Conquista.values.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${obtidas.length} de $total conquistados',
          style: textos.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: total == 0 ? 0.0 : obtidas.length / total,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
          color: Cores.trofeu,
          backgroundColor: Cores.bloqueado,
          semanticsLabel: '${obtidas.length} de $total troféus conquistados',
        ),
        const SizedBox(height: 12),
        for (final conquista in Conquista.values)
          _Trofeu(conquista: conquista, obtidaEm: obtidas[conquista]),
      ],
    );
  }
}

class _Trofeu extends StatelessWidget {
  const _Trofeu({required this.conquista, required this.obtidaEm});

  final Conquista conquista;
  final DateTime? obtidaEm;

  String get _situacao => switch (obtidaEm) {
    final data? =>
      'Conquistado em ${data.day.toString().padLeft(2, '0')}/'
          '${data.month.toString().padLeft(2, '0')}/${data.year}',
    null => 'Disponível na trilha',
  };

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final ganho = obtidaEm != null;

    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mesmo botão em relevo dos módulos da trilha.
            Container(
              width: 60,
              height: 60,
              margin: const EdgeInsets.only(bottom: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ganho ? Cores.trofeu : Cores.bloqueado,
                boxShadow: [
                  BoxShadow(
                    color: ganho ? Cores.trofeuEscuro : Cores.bloqueadoEscuro,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                switch (conquista) {
                  Conquista.pontoDePartida => Icons.flag,
                  Conquista.primeiraResposta => Icons.chat_bubble,
                  Conquista.naPontaDaLingua => Icons.star,
                  Conquista.baseFormada => Icons.emoji_events,
                  Conquista.conexoesCertas => Icons.extension,
                },
                size: 28,
                color: ganho ? Cores.tinta : Cores.tintaSuave,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conquista.titulo,
                    style: textos.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: ganho ? Cores.tinta : Cores.tintaSuave,
                    ),
                  ),
                  Text(
                    conquista.comoGanhar,
                    style: textos.bodyMedium?.copyWith(color: Cores.tintaSuave),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _situacao,
                    style: textos.labelMedium?.copyWith(
                      color: ganho ? Cores.verde : Cores.tintaSuave,
                      fontWeight: FontWeight.w700,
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
