import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:cryptography/helpers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

/// Formas de proteger a senha. O nome fica salvo em cada conta: para mudar os
/// parâmetros, crie um esquema novo em vez de alterar um existente.
enum EsquemaSenha {
  /// Usado em Android e Windows.
  argon2id,

  /// Usado no navegador, onde roda na criptografia nativa. O Argon2id em
  /// JavaScript congelaria a tela.
  pbkdf2;

  static const padrao = kIsWeb ? pbkdf2 : argon2id;

  KdfAlgorithm get _algoritmo => switch (this) {
    argon2id => Argon2id(
      memory: 19456, // em KiB, cerca de 19 MB
      iterations: 2,
      parallelism: 1,
      hashLength: 32,
    ),
    pbkdf2 => Pbkdf2.hmacSha256(iterations: 600000, bits: 256),
  };
}

typedef SenhaProtegida = ({
  Uint8List hash,
  Uint8List sal,
  EsquemaSenha esquema,
});

/// Gera o hash da senha com um sal aleatório. A senha em si nunca é guardada.
Future<SenhaProtegida> protegerSenha(String senha) async {
  const esquema = EsquemaSenha.padrao;
  final aleatorio = Random.secure();
  final sal = Uint8List.fromList(
    List.generate(16, (_) => aleatorio.nextInt(256)),
  );
  return (
    hash: await _derivar(senha, sal, esquema),
    sal: sal,
    esquema: esquema,
  );
}

Future<bool> senhaConfere(String senha, SenhaProtegida salva) async {
  final hash = await _derivar(senha, salva.sal, salva.esquema);
  return constantTimeBytesEquality.equals(hash, salva.hash);
}

Future<Uint8List> _derivar(
  String senha,
  List<int> sal,
  EsquemaSenha esquema,
) async {
  final chave = await esquema._algoritmo.deriveKeyFromPassword(
    password: senha,
    nonce: sal,
  );
  return Uint8List.fromList(await chave.extractBytes());
}
