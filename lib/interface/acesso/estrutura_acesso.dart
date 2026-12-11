import 'package:flutter/material.dart';

import '../../app.dart';
import '../tema.dart';

/// Moldura das telas de login e de criar conta: topo verde com a marca e o
/// formulário em um painel claro.
class EstruturaAcesso extends StatelessWidget {
  const EstruturaAcesso({
    super.key,
    required this.titulo,
    required this.descricao,
    required this.formulario,
    this.mostrarVoltar = false,
  });

  final String titulo;
  final String descricao;
  final Widget formulario;
  final bool mostrarVoltar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Cores.verde,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, limites) {
            // Em telas largas o painel vira um cartão solto no meio.
            final larga = limites.maxWidth > 600;

            final painel = Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Cores.fundo,
                borderRadius: larga
                    ? BorderRadius.circular(28)
                    : const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    titulo,
                    style: textos.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    descricao,
                    style: textos.bodyLarge?.copyWith(color: Cores.tintaSuave),
                  ),
                  const SizedBox(height: 24),
                  formulario,
                ],
              ),
            );

            final conteudo = Column(
              mainAxisAlignment: larga
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                _Marca(mostrarVoltar: mostrarVoltar),
                if (larga) painel else Expanded(child: painel),
              ],
            );

            return SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: limites.maxHeight,
                    maxWidth: larga ? 460 : double.infinity,
                  ),
                  child: Padding(
                    padding: EdgeInsets.only(bottom: larga ? 32 : 0),
                    child: larga ? conteudo : IntrinsicHeight(child: conteudo),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Marca extends StatelessWidget {
  const _Marca({required this.mostrarVoltar});

  final bool mostrarVoltar;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (mostrarVoltar)
          const Positioned(
            left: 8,
            top: 8,
            child: BackButton(color: Colors.white),
          ),
        SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.only(top: 36, bottom: 28),
            child: Column(
              children: [
                // Mesmo botão em relevo dos módulos da trilha.
                Container(
                  width: 84,
                  height: 84,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(color: Cores.verdeEscuro, offset: Offset(0, 6)),
                    ],
                  ),
                  child: const Icon(
                    Icons.fitness_center,
                    size: 38,
                    color: Cores.verde,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  nomeDoApp,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
