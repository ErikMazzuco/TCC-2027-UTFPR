import 'package:flutter/material.dart';

import '../../dominio/modulo.dart';
import '../tema.dart';

/// Um ponto da trilha: botão redondo com o título do módulo embaixo.
class ItemTrilha extends StatelessWidget {
  const ItemTrilha({super.key, required this.modulo, this.aoTocar});

  final Modulo modulo;

  /// Nulo quando o módulo está bloqueado.
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final disponivel = modulo.disponivel;

    return Semantics(
      container: true,
      button: true,
      enabled: disponivel,
      child: InkWell(
        onTap: aoTocar,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: disponivel ? Cores.verde : Cores.bloqueado,
                  // Sombra sólida: dá a aparência de botão em relevo.
                  boxShadow: [
                    BoxShadow(
                      color: disponivel
                          ? Cores.verdeEscuro
                          : Cores.bloqueadoEscuro,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Icon(
                  disponivel ? Icons.directions_run : Icons.lock_outline,
                  size: 46,
                  color: disponivel ? Colors.white : Cores.tintaSuave,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Módulo ${modulo.numero}',
                style: textos.labelLarge?.copyWith(
                  color: disponivel ? Cores.verde : Cores.tintaSuave,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                modulo.titulo,
                textAlign: TextAlign.center,
                style: textos.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: disponivel ? Cores.tinta : Cores.tintaSuave,
                ),
              ),
              if (!disponivel) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Cores.bloqueado,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Lança em breve',
                    style: textos.labelMedium?.copyWith(color: Cores.tinta),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Pontinhos que ligam um módulo ao próximo.
class ConectorTrilha extends StatelessWidget {
  const ConectorTrilha({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 4; i++)
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.symmetric(vertical: 5),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Cores.bloqueadoEscuro,
            ),
          ),
      ],
    );
  }
}
