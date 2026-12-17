import 'package:material_ui/material_ui.dart';

import 'tema.dart';

const _caminhoIcone = 'assets/icon/fittrilha_icon.png';

/// Emblema oficial do FitTrilha usado na Splash Screen, no Onboarding e nas
/// telas de acesso.
class EmblemaApp extends StatelessWidget {
  const EmblemaApp({super.key, this.tamanho = 96, this.bordaClara = false});

  final double tamanho;

  /// Adiciona uma borda suave quando o emblema aparece sobre fundo verde.
  final bool bordaClara;

  @override
  Widget build(BuildContext context) {
    final raio = tamanho * 0.24;

    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        color: Cores.verde,
        borderRadius: BorderRadius.circular(raio),
        border: bordaClara
            ? Border.all(color: Colors.white.withValues(alpha: 0.35), width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: context.cores.verdeEscuro,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(raio - (bordaClara ? 2 : 0)),
        child: Image.asset(
          _caminhoIcone,
          width: tamanho,
          height: tamanho,
          fit: BoxFit.cover,
          semanticLabel: 'Ícone do aplicativo FitTrilha',
          errorBuilder: (_, _, _) => Icon(
            Icons.fitness_center,
            size: tamanho * 0.48,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
