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

/// A conta online existe, mas falta digitar o código enviado por e-mail (#47).
class ConfirmacaoNecessaria extends ErroConta {
  const ConfirmacaoNecessaria({required this.codigoEnviado})
    : super('Confirme seu e-mail para entrar.');

  /// Verdadeiro quando um código acabou de sair para o e-mail.
  final bool codigoEnviado;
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

/// Códigos do Supabase têm de 6 a 10 números, conforme a configuração.
const tamanhoMaximoCodigo = 10;

String? validarCodigo(String? codigo) =>
    RegExp(r'^\d{6,10}$').hasMatch(codigo ?? '')
    ? null
    : 'Digite os números do código que chegou no e-mail';

String? validarSenhaNova(String? senha) =>
    (senha ?? '').length < tamanhoMinimoSenha
    ? 'Use pelo menos $tamanhoMinimoSenha caracteres'
    : null;
