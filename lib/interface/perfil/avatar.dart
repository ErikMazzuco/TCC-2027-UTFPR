import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../tema.dart';

/// Foto da pessoa, ou a inicial do nome quando não há foto.
class AvatarConta extends StatelessWidget {
  const AvatarConta({
    super.key,
    required this.nome,
    required this.foto,
    required this.raio,
    this.claro = false,
  });

  final String nome;
  final Uint8List? foto;
  final double raio;

  /// Para usar sobre fundo verde.
  final bool claro;

  @override
  Widget build(BuildContext context) {
    final inicial = nome.trim().characters.firstOrNull ?? '?';

    return CircleAvatar(
      radius: raio,
      backgroundColor: claro ? Colors.white : Cores.verde,
      foregroundImage: switch (foto) {
        final bytes? => MemoryImage(bytes),
        null => null,
      },
      child: Text(
        inicial.toUpperCase(),
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          color: claro ? Cores.verde : Colors.white,
          fontSize: raio * 0.8,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
