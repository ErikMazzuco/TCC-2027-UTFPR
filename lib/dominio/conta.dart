import 'dart:typed_data';

import 'rede_social.dart';

/// Pessoa que usa o app neste aparelho.
class Conta {
  const Conta({
    required this.id,
    required this.nome,
    required this.email,
    this.foto,
    this.redes = const {},
    this.consentimentoLgpdEm,
    this.versaoPrivacidade,
    this.idNuvem,
  });

  final int id;
  final String nome;
  final String email;
  final Uint8List? foto;
  final Map<RedeSocial, String> redes;
  final DateTime? consentimentoLgpdEm;
  final String? versaoPrivacidade;

  /// Usuário da conta online. Nulo em conta só deste aparelho.
  final String? idNuvem;

  bool get online => idNuvem != null;

  String get primeiroNome => nome.split(RegExp(r'\s+')).first;
}

/// Problema que a pessoa pode resolver; a mensagem vai direto para a tela.
class ErroConta implements Exception {
  const ErroConta(this.mensagem);

  final String mensagem;

  @override
  String toString() => mensagem;
}

const tamanhoMinimoSenha = 8;

String normalizarEmail(String email) => email.trim().toLowerCase();

// Cada validação devolve a mensagem de erro, ou nulo quando está tudo certo.

String? validarNome(String? nome) =>
    (nome ?? '').trim().isEmpty ? 'Digite seu nome' : null;

String? validarEmail(String? email) {
  final texto = (email ?? '').trim();
  if (texto.isEmpty) return 'Digite seu e-mail';
  final valido = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(texto);
  return valido ? null : 'Confira o e-mail, por exemplo: nome@email.com';
}

String? validarSenhaNova(String? senha) =>
    (senha ?? '').length < tamanhoMinimoSenha
    ? 'Use pelo menos $tamanhoMinimoSenha caracteres'
    : null;
