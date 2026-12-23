import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plataforma_fitness/dados/nuvem/nuvem_supabase.dart';
import 'package:plataforma_fitness/dados/nuvem/volta_do_google.dart';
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
    nuvem = NuvemSupabase(cliente, VoltaDoGoogle());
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

  group('Google (#61)', () {
    const links = 'com.llfbandit.app_links/events';
    const navegador = 'plugins.flutter.io/url_launcher';
    const mensagens = StandardMethodCodec();
    late TestDefaultBinaryMessenger sistema;
    late List<Uri> paginas;

    /// O Android entrega ao app o endereço em que a página do Google terminou.
    Future<void> receberLink(String endereco) => sistema.handlePlatformMessage(
      links,
      mensagens.encodeSuccessEnvelope(endereco),
      (_) {},
    );

    /// Espera a biblioteca reconhecer o link como uma volta do Google.
    Future<void> voltarCom(String parametros) async {
      final aviso = nuvem.voltasDoGoogle.first;
      await receberLink('br.edu.utfpr.fittrilha://entrar?$parametros');
      await aviso;
    }

    setUp(() async {
      sistema =
          TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
      // O teste do Flutter bloqueia a rede; aqui ela só vai até esta máquina.
      HttpOverrides.global = null;
      paginas = [];
      sistema
        ..setMockMethodCallHandler(
          const MethodChannel(links),
          (_) async => null,
        )
        ..setMockMethodCallHandler(const MethodChannel(navegador), (
          pedido,
        ) async {
          final dados = pedido.arguments as Map<Object?, Object?>;
          paginas.add(Uri.parse(dados['url']! as String));
          return true;
        });

      auth.respostas['GET settings'] = (
        200,
        {
          'external': {'email': true, 'google': true},
        },
      );
      final volta = VoltaDoGoogle();
      await Supabase.initialize(
        url: auth.endereco,
        publishableKey: 'chave-de-teste',
        authOptions: FlutterAuthClientOptions(
          autoRefreshToken: false,
          localStorage: const EmptyLocalStorage(),
          pkceAsyncStorage: _Memoria(),
          detectSessionInUriPredicate: volta.reconhecer,
        ),
      );
      nuvem = NuvemSupabase(
        Supabase.instance.client,
        volta,
        servidor: auth.endereco,
      );
    });
    tearDown(() => Supabase.instance.dispose());

    Map<String, Object?> sessaoDoGoogle() {
      final dados = sessao();
      return {
        ...dados,
        'user': {
          ...dados['user']! as Map<String, Object?>,
          'user_metadata': {'full_name': 'Ana Lima', 'avatar_url': 'https://x'},
        },
      };
    }

    test('abre a página, volta para o app e troca o código', () async {
      auth.respostas['POST token'] = (200, sessaoDoGoogle());
      expect(await nuvem.googleLigado(), isTrue);

      await nuvem.abrirGoogle();
      final pagina = paginas.single;
      expect(pagina.path, '/auth/v1/authorize');
      expect(pagina.queryParameters, containsPair('provider', 'google'));
      expect(
        pagina.queryParameters,
        containsPair('redirect_to', 'br.edu.utfpr.fittrilha://entrar'),
      );
      expect(
        pagina.queryParameters,
        containsPair('prompt', 'select_account'),
        reason: 'num aparelho dividido, cada pessoa escolhe a sua conta',
      );
      expect(await nuvem.receberVoltaDoGoogle(), isNull);

      await voltarCom('code=abc');
      expect(await nuvem.receberVoltaDoGoogle(), (
        id: 'usuario-1',
        email: email,
      ));
      expect(auth.pedidos.last.corpo, containsPair('auth_code', 'abc'));
      expect(
        auth.pedidos.last.corpo['code_verifier'],
        isNotEmpty,
        reason: 'só o aparelho que abriu a página consegue entrar',
      );
      expect(await nuvem.receberVoltaDoGoogle(), isNull, reason: 'só uma vez');
    });

    test('desistir no Google, código vencido e queda da internet', () async {
      await voltarCom(
        'error=access_denied&error_description=desistiu#error=access_denied',
      );
      await expectLater(nuvem.receberVoltaDoGoogle(), recusa('não foi'));

      auth.recusar('POST token', 404, 'flow_state_not_found');
      await nuvem.abrirGoogle();
      await voltarCom('code=velho');
      await expectLater(nuvem.receberVoltaDoGoogle(), recusa('não foi'));

      auth.recusar('POST token', 503, 'fora_do_ar');
      await nuvem.abrirGoogle();
      await voltarCom('code=abc');
      await expectLater(
        nuvem.receberVoltaDoGoogle(),
        throwsA(isA<SemInternet>()),
      );
      expect(nuvem.usuarioConectado, isNull);
    });

    test(
      'outros links e a entrada com senha não são volta do Google',
      () async {
        await receberLink('br.edu.utfpr.fittrilha://entrar');
        auth.respostas['POST token'] = (200, sessao());
        await nuvem.entrar(email: email, senha: 'senha-a1');
        expect(await nuvem.receberVoltaDoGoogle(), isNull);
      },
    );

    test('sair esquece a volta que ninguém buscou', () async {
      auth.respostas['POST logout'] = (204, '');
      await voltarCom('error=access_denied');
      await nuvem.sair();
      expect(await nuvem.receberVoltaDoGoogle(), isNull);
    });

    test('desligado no Supabase: sem botão e sem abrir a página', () async {
      auth.respostas['GET settings'] = (
        200,
        {
          'external': {'email': true, 'google': false},
        },
      );
      expect(await nuvem.googleLigado(), isFalse);
      await expectLater(nuvem.abrirGoogle(), recusa('desligada'));
      expect(paginas, isEmpty);
    });

    test('sem internet o botão some e volta com ela', () async {
      final ligado = auth.respostas.remove('GET settings')!;
      expect(await nuvem.googleLigado(), isFalse);
      auth.respostas['GET settings'] = ligado;
      expect(await nuvem.googleLigado(), isTrue);

      await auth.fechar();
      expect(await nuvem.googleLigado(), isTrue, reason: 'já sabe a resposta');
      await expectLater(nuvem.abrirGoogle(), throwsA(isA<SemInternet>()));
      expect(paginas, isEmpty);
    });
  });
}
