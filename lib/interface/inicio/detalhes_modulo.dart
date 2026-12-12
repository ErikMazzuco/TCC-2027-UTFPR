import 'package:flutter/material.dart';

import '../../dominio/modulo.dart';
import '../icones_licao.dart';
import '../tema.dart';

/// Painel com o objetivo do módulo e a lista de lições.
class DetalhesModulo extends StatelessWidget {
  const DetalhesModulo({super.key, required this.modulo});

  final Modulo modulo;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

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
            Text('Objetivo', style: textos.titleSmall),
            const SizedBox(height: 4),
            Text(modulo.objetivo, style: textos.bodyLarge),
            const SizedBox(height: 16),
            Text('O que você vai ver', style: textos.titleSmall),
            for (final licao in modulo.licoes)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(iconeDaLicao(licao.id), color: Cores.verde),
                title: Text(licao.titulo),
              ),
          ],
        ),
      ),
    );
  }
}
