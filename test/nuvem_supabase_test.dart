import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:plataforma_fitness/dados/nuvem/nuvem_supabase.dart';
import 'package:plataforma_fitness/dominio/nuvem.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef Pedido = ({String rota, Map<String, dynamic> corpo});

/// Autenticação de mentira na própria máquina, com o formato das respostas do
/// Supabase. Testa a conversa pela rede sem tocar no projeto real.
class AuthFalso {
  AuthFalso._(this._servidor) {
    _servidor.listen((pedido) async {
      final texto = await utf8.decoder.bind(pedido).join();
      final rota = '${pedido.method} ${pedido.uri.path.split('/').last}';
      pedidos.add((
        rota: rota,
        corpo: texto.isEmpty
            ? const {}
            : jsonDecode(texto) as Map<String, dynamic>,
      ));
      final (status, corpo) =
          respostas[rota] ?? (404, {'code': 'sem_resposta', 'message': rota});
      pedido.response
        ..statusCode = status
        ..headers.contentType = ContentType.json
        ..headers.set('x-supabase-api-version', '2024-01-01')
        ..write(jsonEncode(corpo));
      await pedido.response.close();
    });
  }

  static Future<AuthFalso> abrir() async =>
      AuthFalso._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0));

  final HttpServer _servidor;
  final respostas = <String, (int, Object)>{};
  final pedidos = <Pedido>[];

  String get endereco => 'http://127.0.0.1:${_servidor.port}';

  void recusar(String rota, int status, String codigo) =>
      respostas[rota] = (status, {'code': codigo, 'message': codigo});

  Future<void> fechar() => _servidor.close(force: true);
}

class _Memoria extends GotrueAsyncStorage {
  final _itens = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _itens[key];

  @override
  Future<void> setItem({required String key, required String value}) async =>
      _itens[key] = value;

  @override
  Future<void> removeItem({required String key}) async => _itens.remove(key);
}

Map<String, Object?> usuario({bool jaCadastrado = false}) => {
  'id': 'usuario-1',
  'aud': 'authenticated',
  'email': 'ana@email.com',
  'created_at': '2026-12-23T12:00:00Z',
  'app_metadata': <String, Object?>{},
  'user_metadata': {'nome': 'Ana Lima'},
  'identities': [
    if (!jaCadastrado)
      {
        'id': 'usuario-1',
        'identity_id': 'identidade-1',
        'user_id': 'usuario-1',
        'provider': 'email',
        'identity_data': <String, Object?>{},
        'created_at': '2026-12-23T12:00:00Z',
        'last_sign_in_at': '2026-12-23T12:00:00Z',
        'updated_at': '2026-12-23T12:00:00Z',
      },
  ],
};

Map<String, Object?> sessao() {
  String parte(Object valor) =>
      base64Url.encode(utf8.encode(jsonEncode(valor))).replaceAll('=', '');
  final vence =
      DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
      1000;
  return {
    'access_token':
        '${parte({'alg': 'HS256', 'typ': 'JWT'})}.'
        '${parte({'sub': 'usuario-1', 'exp': vence})}.assinatura',
    'token_type': 'bearer',
    'expires_in': 3600,
    'refresh_token': 'renovar',
    'user': usuario(),
  };
}

/// Códigos por e-mail (#47) pela biblioteca de verdade do Supabase.
void main() {
  const email = 'ana@email.com';
  late AuthFalso auth;
  late SupabaseClient cliente;
  late NuvemSupabase nuvem;

  setUp(() async {
    auth = await AuthFalso.abrir();
    cliente = SupabaseClient(
      auth.endereco,
      'chave-de-teste',
      authOptions: AuthClientOptions(
        autoRefreshToken: false,
        pkceAsyncStorage: _Memoria(),
      ),
    );
    nuvem = NuvemSupabase(cliente);
  });
  tearDown(() async {
    await cliente.dispose();
    await auth.fechar();
  });

  Future<String> criarAna() =>
      nuvem.criarConta(nome: 'Ana Lima', email: email, senha: 'senha-a1');

  Matcher recusa(Pattern mensagem) => throwsA(
    isA<RecusaNuvem>().having(
      (e) => e.mensagem,
      'mensagem',
      contains(mensagem),
    ),
  );

  test('criar conta: com sessão entra, sem sessão pede o código', () async {
    auth.respostas['POST signup'] = (200, usuario());
    await expectLater(
      criarAna(),
      throwsA(
        isA<EmailNaoConfirmado>().having(
          (e) => e.codigoEnviado,
          'codigoEnviado',
          isTrue,
        ),
      ),
    );
    expect(nuvem.usuarioConectado, isNull);

    auth.respostas['POST signup'] = (200, sessao());
    expect(await criarAna(), 'usuario-1');
  });

  test('criar conta com e-mail que já tem dono', () async {
    auth.respostas['POST signup'] = (200, usuario(jaCadastrado: true));
    await expectLater(criarAna(), throwsA(isA<EmailJaCadastrado>()));
  });

  test('confirmar o e-mail abre a sessão com a última senha', () async {
    auth.respostas['POST verify'] = (200, sessao());
    auth.recusar('PUT user', 422, 'same_password');

    final id = await nuvem.confirmarEmail(
      email: email,
      senha: 'senha-a1',
      codigo: '123456',
    );

    expect(id, 'usuario-1');
    expect(nuvem.usuarioConectado, 'usuario-1');
    final [verificar, trocar] = auth.pedidos;
    expect(verificar.corpo, containsPair('type', 'signup'));
    expect(verificar.corpo, containsPair('email', email));
    expect(verificar.corpo, containsPair('token', '123456'));
    expect(trocar.corpo, containsPair('password', 'senha-a1'));
  });

  test('código errado ou vencido', () async {
    auth.recusar('POST verify', 403, 'otp_expired');
    await expectLater(
      nuvem.confirmarEmail(email: email, senha: 'senha-a1', codigo: '000000'),
      throwsA(isA<CodigoInvalido>()),
    );
    await expectLater(
      nuvem.confirmarCodigoSenha(email: email, codigo: '000000'),
      throwsA(isA<CodigoInvalido>()),
    );
    expect(nuvem.usuarioConectado, isNull);
  });

  test('entrar sem ter confirmado', () async {
    auth.recusar('POST token', 400, 'email_not_confirmed');
    await expectLater(
      nuvem.entrar(email: email, senha: 'senha-a1'),
      throwsA(
        isA<EmailNaoConfirmado>().having(
          (e) => e.codigoEnviado,
          'codigoEnviado',
          isFalse,
        ),
      ),
    );
  });

  test('senha nova: código, troca e senha repetida', () async {
    auth.respostas['POST recover'] = (200, <String, Object?>{});
    auth.respostas['POST verify'] = (200, sessao());
    auth.respostas['PUT user'] = (200, usuario());

    await expectLater(
      nuvem.trocarSenha('senha-nova'),
      throwsA(isA<SemSessao>()),
      reason: 'sem o código não há sessão',
    );
    await nuvem.enviarCodigoSenha(email);
    await nuvem.confirmarCodigoSenha(email: email, codigo: '123456');
    expect(auth.pedidos.last.corpo, containsPair('type', 'recovery'));
    expect(await nuvem.trocarSenha('senha-nova'), 'usuario-1');
    expect(auth.pedidos.last.corpo, containsPair('password', 'senha-nova'));

    auth.recusar('PUT user', 422, 'same_password');
    expect(await nuvem.trocarSenha('senha-nova'), 'usuario-1');
    auth.recusar('PUT user', 422, 'weak_password');
    await expectLater(nuvem.trocarSenha('12345678'), recusa('Senha fraca'));
  });

  test('problemas no envio não parecem falta de internet', () async {
    for (final (status, codigo, mensagem) in [
      (500, 'unexpected_failure', 'enviar o e-mail'),
      (429, 'over_email_send_rate_limit', 'Espere um pouco'),
      (400, 'email_address_not_authorized', 'ainda não está ligado'),
      (400, 'email_address_invalid', 'Confira se'),
    ]) {
      auth
        ..recusar('POST recover', status, codigo)
        ..recusar('POST resend', status, codigo)
        ..recusar('POST signup', status, codigo);
      await expectLater(nuvem.enviarCodigoSenha(email), recusa(mensagem));
      await expectLater(nuvem.reenviarConfirmacao(email), recusa(mensagem));
      await expectLater(criarAna(), recusa(mensagem));
    }
  });

  test('servidor fora do ar continua sendo falta de internet', () async {
    auth.recusar('POST recover', 503, 'fora_do_ar');
    await expectLater(
      nuvem.enviarCodigoSenha(email),
      throwsA(isA<SemInternet>()),
    );
    await auth.fechar();
    await expectLater(
      nuvem.enviarCodigoSenha(email),
      throwsA(isA<SemInternet>()),
    );
  });
}
