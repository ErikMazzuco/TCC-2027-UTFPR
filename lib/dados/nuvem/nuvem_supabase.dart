import 'package:supabase_flutter/supabase_flutter.dart';

import '../../dominio/conquista.dart';
import '../../dominio/nuvem.dart';
import '../../dominio/painel.dart';
import '../../dominio/quiz.dart';
import '../../dominio/rede_social.dart';
import 'nuvem_desligada.dart';

/// Endereço e chave pública do projeto, vindos do `.env` (fora do Git) por
/// `--dart-define-from-file=.env`. Vazios: app só no aparelho.
const _endereco = String.fromEnvironment('SUPABASE_URL');
const _chavePublica = String.fromEnvironment('SUPABASE_CHAVE_PUBLICA');

/// Liga o Supabase se o app foi gerado com a configuração; senão, devolve a
/// nuvem desligada.
Future<ServicoNuvem> abrirNuvem() async {
  if (_endereco.isEmpty || _chavePublica.isEmpty) return const NuvemDesligada();
  await Supabase.initialize(url: _endereco, publishableKey: _chavePublica);
  return NuvemSupabase(Supabase.instance.client);
}

/// Conta online no Supabase: Auth para e-mail e senha, tabelas com RLS para o
/// perfil e o progresso e Storage para a foto (esquema em
/// `supabase/migrations/`).
class NuvemSupabase implements ServicoNuvem {
  NuvemSupabase(this._cliente);

  final SupabaseClient _cliente;

  static const _bucketFotos = 'fotos';

  @override
  bool get ativa => true;

  @override
  String? get usuarioConectado => _cliente.auth.currentUser?.id;

  @override
  Future<String> criarConta({
    required String nome,
    required String email,
    required String senha,
  }) => _enviandoEmail(() async {
    final resposta = await _cliente.auth.signUp(
      email: email,
      password: senha,
      data: {'nome': nome},
    );
    final usuario = resposta.user;
    if (usuario != null && resposta.session != null) return usuario.id;
    // Sem sessão, o projeto pede confirmação de e-mail. Se o e-mail já tem
    // conta confirmada, o Supabase devolve um usuário sem identidades em vez
    // de um erro.
    if (usuario?.identities?.isEmpty ?? false) throw const EmailJaCadastrado();
    throw const EmailNaoConfirmado(codigoEnviado: true);
  });

  @override
  Future<String> confirmarEmail({
    required String email,
    required String senha,
    required String codigo,
  }) => _traduzir(() async {
    final resposta = await _cliente.auth.verifyOTP(
      email: email,
      token: codigo,
      type: OtpType.signup,
    );
    // Quem repete o cadastro antes de confirmar continua, no Supabase, com a
    // senha da primeira vez. Agora que o e-mail foi provado, vale a última. O
    // código já foi gasto: uma falha aqui não pode impedir a entrada.
    try {
      await _cliente.auth.updateUser(UserAttributes(password: senha));
    } on AuthException {
      // Quase sempre é "same_password": a senha já era esta.
    }
    return resposta.user!.id;
  });

  @override
  Future<void> reenviarConfirmacao(String email) => _enviandoEmail(
    () => _cliente.auth.resend(email: email, type: OtpType.signup),
  );

  @override
  Future<void> enviarCodigoSenha(String email) =>
      _enviandoEmail(() => _cliente.auth.resetPasswordForEmail(email));

  @override
  Future<void> confirmarCodigoSenha({
    required String email,
    required String codigo,
  }) => _traduzir(
    () => _cliente.auth.verifyOTP(
      email: email,
      token: codigo,
      type: OtpType.recovery,
    ),
  );

  @override
  Future<String> trocarSenha(String senha) => _traduzir(() async {
    final usuario = usuarioConectado;
    if (usuario == null) throw const SemSessao();
    try {
      await _cliente.auth.updateUser(UserAttributes(password: senha));
    } on AuthApiException catch (erro) {
      // Lembrou da senha antiga e digitou a mesma: já está valendo.
      if (erro.code != 'same_password') rethrow;
    }
    return usuario;
  });

  @override
  Future<String> entrar({required String email, required String senha}) =>
      _traduzir(() async {
        final resposta = await _cliente.auth.signInWithPassword(
          email: email,
          password: senha,
        );
        return resposta.user!.id;
      });

  @override
  Future<void> sair() => _traduzir(() => _cliente.auth.signOut());

  @override
  Future<RetratoConta> baixar(String usuario) => _traduzir(() async {
    _conferirSessao(usuario);
    final (perfil, licoes, conquistas, quizzes) = await (
      _cliente.from('perfis').select().eq('usuario_id', usuario).maybeSingle(),
      _cliente.from('licoes_concluidas').select().eq('usuario_id', usuario),
      _cliente.from('conquistas_obtidas').select().eq('usuario_id', usuario),
      _cliente.from('resultados_quiz').select().eq('usuario_id', usuario),
    ).wait;

    return RetratoConta(
      perfil: perfil == null ? null : await _perfil(perfil),
      nomeCadastro: _cliente.auth.currentUser?.userMetadata?['nome'] as String?,
      progresso: ProgressoNuvem(
        licoes: {
          for (final linha in licoes)
            linha['licao'] as String: _data(linha['concluida_em']),
        },
        conquistas: {
          // Troféu que esta versão do app não conhece fica de fora.
          for (final linha in conquistas)
            ?Conquista.values.asNameMap()[linha['conquista']]: _data(
              linha['obtida_em'],
            ),
        },
        quizzes: {
          for (final linha in quizzes)
            linha['quiz'] as String: ResultadoQuiz(
              quizId: linha['quiz'] as String,
              melhorAcertos: linha['melhor_acertos'] as int,
              totalPerguntas: linha['total_perguntas'] as int,
              tentativas: linha['tentativas'] as int,
              aprovado: linha['aprovado'] as bool,
              atualizadoEm: _data(linha['atualizado_em']),
            ),
        },
      ),
    );
  });

  @override
  Future<void> enviarPerfil(String usuario, PerfilNuvem perfil) =>
      _traduzir(() async {
        _conferirSessao(usuario);
        final caminhoFoto = '$usuario/perfil.png';
        final fotos = _cliente.storage.from(_bucketFotos);
        if (perfil.foto case final foto?) {
          await fotos.uploadBinary(
            caminhoFoto,
            foto,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/png',
            ),
          );
        } else {
          // Apagar o que não existe não é erro.
          await fotos.remove([caminhoFoto]);
        }
        await _cliente.from('perfis').upsert({
          'usuario_id': usuario,
          'nome': perfil.nome,
          'redes': {
            for (final MapEntry(:key, :value) in perfil.redes.entries)
              key.name: value,
          },
          'foto_caminho': perfil.foto == null ? null : caminhoFoto,
          'consentimento_lgpd_em': perfil.consentimentoLgpdEm
              ?.toUtc()
              .toIso8601String(),
          'versao_privacidade': perfil.versaoPrivacidade,
          'atualizado_em': perfil.atualizadoEm.toUtc().toIso8601String(),
        });
      });

  @override
  Future<void> enviarProgresso(String usuario, ProgressoNuvem progresso) =>
      _traduzir(() async {
        _conferirSessao(usuario);
        await [
          if (progresso.licoes.isNotEmpty)
            _cliente.from('licoes_concluidas').upsert([
              for (final MapEntry(:key, :value) in progresso.licoes.entries)
                {
                  'usuario_id': usuario,
                  'licao': key,
                  'concluida_em': value.toUtc().toIso8601String(),
                },
            ]),
          if (progresso.conquistas.isNotEmpty)
            _cliente.from('conquistas_obtidas').upsert([
              for (final MapEntry(:key, :value) in progresso.conquistas.entries)
                {
                  'usuario_id': usuario,
                  'conquista': key.name,
                  'obtida_em': value.toUtc().toIso8601String(),
                },
            ]),
          if (progresso.quizzes.isNotEmpty)
            _cliente.from('resultados_quiz').upsert([
              for (final r in progresso.quizzes.values)
                {
                  'usuario_id': usuario,
                  'quiz': r.quizId,
                  'melhor_acertos': r.melhorAcertos,
                  'total_perguntas': r.totalPerguntas,
                  'tentativas': r.tentativas,
                  'aprovado': r.aprovado,
                  'atualizado_em': r.atualizadoEm.toUtc().toIso8601String(),
                },
            ]),
        ].wait;
      });

  @override
  Future<void> excluirConta(String usuario) => _traduzir(() async {
    _conferirSessao(usuario);
    // A foto sai pela API de Storage (o banco não deixa apagar o arquivo
    // direto); o resto some em cascata com o usuário.
    await _cliente.storage.from(_bucketFotos).remove(['$usuario/perfil.png']);
    await _cliente.rpc<void>('excluir_minha_conta');
    try {
      await _cliente.auth.signOut();
    } on AuthException {
      // O usuário já não existe; a sessão local é limpa mesmo assim.
    }
  });

  @override
  bool get administrador =>
      _cliente.auth.currentUser?.appMetadata['papel'] == 'admin';

  @override
  Future<List<AlunoPainel>> alunos() => _traduzir(() async {
    final linhas = await _cliente.rpc<List<dynamic>>('painel_alunos');
    return [
      for (final linha in linhas.cast<Map<String, dynamic>>())
        AlunoPainel(
          idNuvem: linha['usuario_id'] as String,
          nome: linha['nome'] as String,
          email: linha['email'] as String,
          criadoEm: _data(linha['criado_em']),
          ultimoAcesso: linha['ultimo_acesso'] == null
              ? null
              : _data(linha['ultimo_acesso']),
          progresso: ProgressoNuvem(
            licoes: {
              for (final MapEntry(:key, :value)
                  in (linha['licoes'] as Map<String, dynamic>).entries)
                key: _data(value),
            },
            conquistas: {
              for (final MapEntry(:key, :value)
                  in (linha['conquistas'] as Map<String, dynamic>).entries)
                ?Conquista.values.asNameMap()[key]: _data(value),
            },
            quizzes: {
              for (final q
                  in (linha['quizzes'] as List).cast<Map<String, dynamic>>())
                q['quiz'] as String: ResultadoQuiz(
                  quizId: q['quiz'] as String,
                  melhorAcertos: q['melhor_acertos'] as int,
                  totalPerguntas: q['total_perguntas'] as int,
                  tentativas: q['tentativas'] as int,
                  aprovado: q['aprovado'] as bool,
                  atualizadoEm: _data(q['atualizado_em']),
                ),
            },
          ),
        ),
    ];
  });

  Future<PerfilNuvem> _perfil(Map<String, dynamic> linha) async {
    final caminhoFoto = linha['foto_caminho'] as String?;
    final redesSalvas = (linha['redes'] as Map?) ?? const {};
    return PerfilNuvem(
      nome: linha['nome'] as String,
      redes: {
        // Rede que esta versão do app não conhece fica de fora.
        for (final MapEntry(:key, :value) in redesSalvas.entries)
          ?RedeSocial.values.asNameMap()[key]: value as String,
      },
      foto: caminhoFoto == null
          ? null
          : await _cliente.storage.from(_bucketFotos).download(caminhoFoto),
      consentimentoLgpdEm: linha['consentimento_lgpd_em'] == null
          ? null
          : _data(linha['consentimento_lgpd_em']),
      versaoPrivacidade: linha['versao_privacidade'] as String?,
      atualizadoEm: _data(linha['atualizado_em']),
    );
  }

  void _conferirSessao(String usuario) {
    if (usuarioConectado != usuario) throw const SemSessao();
  }

  static DateTime _data(Object? valor) =>
      aoSegundo(DateTime.parse(valor! as String).toLocal());

  /// Como [_traduzir], para operações que mandam e-mail: erro 500 aqui é
  /// falha no envio (configuração ou limite do serviço), não falta de internet.
  static Future<T> _enviandoEmail<T>(Future<T> Function() operacao) =>
      _traduzir(() async {
        try {
          return await operacao();
        } on AuthRetryableFetchException catch (erro) {
          if (erro.statusCode != '500') rethrow;
          throw const RecusaNuvem(
            'Não conseguimos enviar o e-mail agora. Tente de novo mais tarde.',
          );
        }
      });

  /// Converte os erros do Supabase nas falhas que o app entende.
  static Future<T> _traduzir<T>(Future<T> Function() operacao) async {
    try {
      return await operacao();
    } on FalhaNuvem {
      rethrow;
    } on AuthRetryableFetchException {
      throw const SemInternet();
    } on AuthWeakPasswordException {
      throw const RecusaNuvem(
        'Senha fraca demais. Use letras e números, com pelo menos 8 caracteres.',
      );
    } on AuthApiException catch (erro) {
      throw switch (erro.code) {
        'invalid_credentials' => const CredenciaisInvalidas(),
        'user_already_exists' || 'email_exists' => const EmailJaCadastrado(),
        'email_not_confirmed' => const EmailNaoConfirmado(),
        'otp_expired' => const CodigoInvalido(),
        'email_address_invalid' => const RecusaNuvem(
          'Não conseguimos enviar mensagens para este e-mail. Confira se '
          'digitou certo.',
        ),
        'email_address_not_authorized' => const RecusaNuvem(
          'O envio de e-mails do app ainda não está ligado.',
        ),
        'over_request_rate_limit' ||
        'over_email_send_rate_limit' => const RecusaNuvem(
          'Muitas tentativas seguidas. Espere um pouco e tente de novo.',
        ),
        'session_not_found' ||
        'session_expired' ||
        'refresh_token_not_found' => const SemSessao(),
        _ => RecusaNuvem('A conta online recusou: ${erro.message}'),
      };
    } on AuthSessionMissingException {
      throw const SemSessao();
    } on PostgrestException catch (erro) {
      // JWT vencido ou inválido: a sessão precisa ser renovada entrando de novo.
      if (erro.code == 'PGRST301' || erro.code == 'PGRST303') {
        throw const SemSessao();
      }
      if (erro.code == '42501') {
        throw const RecusaNuvem('Acesso restrito ao administrador.');
      }
      rethrow;
    } on StorageException catch (erro) {
      if (erro.statusCode == '401' || erro.statusCode == '403') {
        throw const SemSessao();
      }
      rethrow;
    } on AuthException {
      rethrow;
    } on Exception {
      // Sem resposta do servidor (rede fora, DNS, tempo esgotado). Os erros
      // com resposta já foram tratados acima; erros de programação (Error)
      // seguem adiante para não serem confundidos com falta de internet.
      throw const SemInternet();
    }
  }
}
