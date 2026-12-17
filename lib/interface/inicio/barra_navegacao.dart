import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../tema.dart';

/// Barra de navegação principal solta das bordas: cantos arredondados, fundo
/// translúcido que desfoca o conteúdo de trás e largura máxima, para os ícones
/// não ficarem distantes em telas largas.
///
/// Use com `Scaffold.extendBody`, para o conteúdo passar por trás da barra.
class BarraNavegacaoFlutuante extends StatelessWidget {
  const BarraNavegacaoFlutuante({
    super.key,
    required this.selecionada,
    required this.aoSelecionar,
    required this.destinos,
  });

  final int selecionada;
  final ValueChanged<int> aoSelecionar;
  final List<NavigationDestination> destinos;

  static const _larguraMaxima = 440.0;
  static const _raio = 28.0;

  @override
  Widget build(BuildContext context) {
    final borda = BorderRadius.circular(_raio);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _larguraMaxima),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: borda,
                boxShadow: [
                  BoxShadow(
                    color: context.cores.tinta.withValues(alpha: 0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: borda,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      // Translúcida o bastante para parecer igual em todas as
                      // abas, com conteúdo colorido ou fundo claro atrás.
                      color: context.cores.cartao.withValues(alpha: 0.5),
                      borderRadius: borda,
                      border: Border.all(
                        color: context.cores.cartao.withValues(alpha: 0.7),
                      ),
                    ),
                    child: NavigationBar(
                      height: 66,
                      backgroundColor: Colors.transparent,
                      surfaceTintColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      elevation: 0,
                      selectedIndex: selecionada,
                      onDestinationSelected: aoSelecionar,
                      destinations: destinos,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
