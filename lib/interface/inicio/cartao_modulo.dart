import 'package:flutter/material.dart';

import '../../dominio/modulo.dart';
import '../tema.dart';

/// Placa do módulo na trilha. Verde quando disponível, cinza quando não.
class CartaoModulo extends StatelessWidget {
  const CartaoModulo({
    super.key,
    required this.modulo,
    this.concluidas = const {},
    this.aoTocar,
  });

  final Modulo modulo;
  final Set<String> concluidas;

  /// Nulo quando o módulo ainda não está disponível.
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final disponivel = modulo.disponivel;
    final tinta = disponivel ? Colors.white : Cores.tintaSuave;
    final borda = BorderRadius.circular(22);
    final feitas = modulo.licoes
        .where((licao) => concluidas.contains(licao.id))
        .length;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borda,
        // Sombra sólida: dá a aparência de botão em relevo.
        boxShadow: [
          BoxShadow(
            color: disponivel ? Cores.verdeEscuro : Cores.bloqueadoEscuro,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: disponivel ? Cores.verde : Cores.bloqueado,
        borderRadius: borda,
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: true,
          enabled: disponivel,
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
                        disponivel ? Icons.info_outline : Icons.lock_outline,
                        color: tinta,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (disponivel) ...[
                    TweenAnimationBuilder(
                      tween: Tween(end: feitas / modulo.licoes.length),
                      duration: const Duration(milliseconds: 600),
                      builder: (_, valor, _) => ExcludeSemantics(
                        child: LinearProgressIndicator(
                          value: valor,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(5),
                          color: Cores.trofeu,
                          backgroundColor: Cores.verdeEscuro,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$feitas de ${modulo.licoes.length} lições concluídas',
                      style: textos.bodyMedium?.copyWith(color: tinta),
                    ),
                  ] else
                    Text(
                      'Lança em breve',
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
