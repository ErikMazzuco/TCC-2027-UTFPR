import 'package:drift/drift.dart';

import '../dominio/conta.dart';
import '../dominio/nuvem.dart';
import '../dominio/painel.dart';
import '../dominio/preferencia_tema.dart';
import '../dominio/privacidade.dart';
import '../dominio/rede_social.dart';
import 'banco/banco.dart';
import 'nuvem/nuvem_desligada.dart';
import 'protetor_senha.dart';

/// Cria contas, controla sessão, onboarding e direitos LGPD.
///
/// O banco do aparelho é o principal. Com a [ServicoNuvem] ativa, a conta
/// também existe online (#44): criar exige internet; entrar valida na nuvem e,
/// sem internet, entra em conta já usada neste aparelho.
class ContasRepositorio {
  ContasRepositorio(this._banco, {this._nuvem = const NuvemDesligada()});

  static const _emailRepetido = ErroConta(
    'Já existe uma conta com este e-mail.',
  );
  static const _codigoSemInternet =
      'Para usar o código é preciso estar conectado à internet.';
  static const _credenciaisInvalidas = ErroConta('E-mail ou senha incorretos.');
  static const _googleSemInternet =
      'Para entrar com o Google é preciso estar conectado à internet.';

  final Banco _banco;
  final ServicoNuvem _nuvem;

  bool get nuvemAtiva => _nuvem.ativa;

  /// A conta conectada é administradora na conta online (#48). Decide só o
  /// que aparece na tela; o banco online é quem libera os dados.
  bool get administrador => _nuvem.ativa && _nuvem.administrador;

  /// Alunos e progresso para o painel do administrador.
  Future<List<AlunoPainel>> alunosDoPainel() => _naNuvem(
    _nuvem.alunos,
    semInternet: 'O painel precisa de internet. Conecte-se e tente de novo.',
  );

  /// Verdadeiro se a apresentação inicial já foi concluída ou se já existe
  /// alguma conta criada neste aparelho.
  Future<bool> onboardingConcluido() async {
    final config = await (_banco.select(
      _banco.configuracoesApp,
    )..where((c) => c.id.equals(1))).getSingleOrNull();
    if (config?.onboardingConcluido ?? false) return true;
    final primeiraConta = await (_banco.select(
      _banco.usuarios,
    )..limit(1)).getSingleOrNull();
    return primeiraConta != null;
  }

  Future<void> concluirOnboarding() {
    return _banco
        .into(_banco.configuracoesApp)
        .insertOnConflictUpdate(
          const ConfiguracoesAppCompanion(
            id: Value(1),
            onboardingConcluido: Value(true),
          ),
        );
  }

  /// Tema escolhido no Perfil (#56). Automático se nunca foi escolhido.
  Future<PreferenciaTema> preferenciaTema() async {
    final config = await (_banco.select(
      _banco.configuracoesApp,
    )..where((c) => c.id.equals(1))).getSingleOrNull();
    return config?.tema ?? PreferenciaTema.automatico;
  }

  Future<void> salvarPreferenciaTema(PreferenciaTema tema) {
    return _banco
        .into(_banco.configuracoesApp)
        .insertOnConflictUpdate(
          ConfiguracoesAppCompanion(id: const Value(1), tema: Value(tema)),
        );
  }

  Future<Conta?> contaAtual() async {
    final consulta = _banco.select(_banco.sessoes).join([
      innerJoin(
        _banco.usuarios,
        _banco.usuarios.id.equalsExp(_banco.sessoes.usuarioId),
      ),
    ]);
    final linha = await consulta.getSingleOrNull();
    return linha == null ? null : _paraConta(linha.readTable(_banco.usuarios));
  }

  /// Cria a conta registrando o consentimento LGPD e já entra nela. Lança
  /// [ConfirmacaoNecessaria] se a conta online pedir o código do e-mail: aí a
  /// conta só é gravada no aparelho em [confirmarCadastro].
  Future<Conta> criar({
    required String nome,
    required String email,
    required String senha,
    String versaoPrivacidade = versaoAvisoPrivacidade,
  }) async {
    final emailNormalizado = normalizarEmail(email);
    // Verificação rápida antes do hash custoso; repetida na transação abaixo.
    if (await _buscar(emailNormalizado) != null) throw _emailRepetido;

    final idNuvem = _nuvem.ativa
        ? await _naNuvem(
            () => _nuvem.criarConta(
              nome: nome.trim(),
              email: emailNormalizado,
              senha: senha,
            ),
            semInternet:
                'Para criar a conta é preciso estar conectado à internet. '
                'Depois, o app funciona também sem conexão.',
          )
        : null;
    return _gravarNova(
      nome: nome,
      email: emailNormalizado,
      senha: senha,
      versaoPrivacidade: versaoPrivacidade,
      idNuvem: idNuvem,
    );
  }

  /// Termina o cadastro com o código recebido por e-mail e entra na conta.
  ///
  /// [nome] vem de quem acabou de preencher o cadastro e aceitou o Aviso de
  /// Privacidade. Sem ele (a pessoa fechou o app e voltou pelo login), o nome
  /// vem da nuvem e o consentimento é pedido na entrada.
  Future<Conta> confirmarCadastro({
    required String email,
    required String senha,
    required String codigo,
    String? nome,
    String versaoPrivacidade = versaoAvisoPrivacidade,
  }) async {
    final emailNormalizado = normalizarEmail(email);
    final idNuvem = await _naNuvem(
      () => _nuvem.confirmarEmail(
        email: emailNormalizado,
        senha: senha,
        codigo: codigo,
      ),
      semInternet: _codigoSemInternet,
    );
    final local = await _buscar(emailNormalizado);
    if (local != null || nome == null) {
      return _vincular(local, idNuvem, emailNormalizado, senha);
    }
    return _gravarNova(
      nome: nome,
      email: emailNormalizado,
      senha: senha,
      versaoPrivacidade: versaoPrivacidade,
      idNuvem: idNuvem,
    );
  }

  Future<void> reenviarConfirmacao(String email) => _naNuvem(
    () => _nuvem.reenviarConfirmacao(normalizarEmail(email)),
    semInternet: _codigoSemInternet,
  );

  /// Envia por e-mail o código para criar uma senha nova (#47).
  Future<void> enviarCodigoSenha(String email) => _naNuvem(
    () => _nuvem.enviarCodigoSenha(normalizarEmail(email)),
    semInternet: _codigoSemInternet,
  );

  /// Confere o código. Depois dele, [redefinirSenha] troca a senha; quem
  /// desistir no meio deve chamar [sair].
  Future<void> confirmarCodigoSenha({
    required String email,
    required String codigo,
  }) => _naNuvem(
    () => _nuvem.confirmarCodigoSenha(
      email: normalizarEmail(email),
      codigo: codigo,
    ),
    semInternet: _codigoSemInternet,
  );

  /// Troca a senha na nuvem e neste aparelho e entra na conta.
  Future<Conta> redefinirSenha({
    required String email,
    required String senha,
  }) async {
    final emailNormalizado = normalizarEmail(email);
    final idNuvem = await _naNuvem(
      () => _nuvem.trocarSenha(senha),
      semInternet: _codigoSemInternet,
    );
    return _vincular(
      await _buscar(emailNormalizado),
      idNuvem,
      emailNormalizado,
      senha,
    );
  }

  /// O botão do Google só aparece quando ele está ligado na conta online
  /// (#61).
  Future<bool> googleLigado() => _nuvem.googleLigado();

  /// Abre a página do Google. Quem volta dela entra por [concluirGoogle].
  Future<void> abrirGoogle() =>
      _naNuvem(_nuvem.abrirGoogle, semInternet: _googleSemInternet);

  /// Avisa que é hora de chamar [concluirGoogle].
  Stream<void> get voltasDoGoogle => _nuvem.voltasDoGoogle;

  /// Termina a entrada de quem voltou da página do Google. Nulo quando ninguém
  /// voltou.
  ///
  /// Quem já tinha conta com o mesmo e-mail continua nela, com o progresso. Na
  /// primeira vez, o nome vem do Google e o consentimento é pedido na entrada.
  Future<Conta?> concluirGoogle() async {
    final usuario = await _naNuvem(
      _nuvem.receberVoltaDoGoogle,
      semInternet: _googleSemInternet,
    );
    if (usuario == null) return null;
    final email = normalizarEmail(usuario.email);
    return _vincular(await _buscar(email), usuario.id, email);
  }

  Future<Conta> _gravarNova({
    required String nome,
    required String email,
    required String senha,
    required String versaoPrivacidade,
    required String? idNuvem,
  }) async {
    final protegida = await protegerSenha(senha);
    final agora = aoSegundo(DateTime.now());
    return _banco.transaction(() async {
      if (await _buscar(email) != null) throw _emailRepetido;
      final usuario = await _banco
          .into(_banco.usuarios)
          .insertReturning(
            UsuariosCompanion.insert(
              nome: nome.trim(),
              email: email,
              hashSenha: protegida.hash,
              salSenha: protegida.sal,
              esquemaSenha: protegida.esquema,
              consentimentoLgpdEm: Value(agora),
              versaoPrivacidade: Value(versaoPrivacidade),
              idNuvem: Value(idNuvem),
              perfilAtualizadoEm: Value(agora),
            ),
          );
      await _conectar(usuario.id);
      await concluirOnboarding();
      return _paraConta(usuario);
    });
  }

  Future<Conta> entrar({required String email, required String senha}) async {
    final emailNormalizado = normalizarEmail(email);
    final local = await _buscar(emailNormalizado);
    if (!_nuvem.ativa) return _entrarNoAparelho(local, senha);

    final String idNuvem;
    try {
      idNuvem = await _nuvem.entrar(email: emailNormalizado, senha: senha);
    } on SemInternet {
      return _entrarNoAparelho(local, senha, semInternet: true);
    } on CredenciaisInvalidas {
      if (local?.esquemaSenha == EsquemaSenha.nenhuma) {
        throw const ErroConta(
          'Você entra nesta conta com o Google. Toque em "Continuar com o '
          'Google".',
        );
      }
      // Conta criada antes da conta online: vai para a nuvem com a mesma
      // senha, levando o progresso na próxima sincronização.
      final antiga =
          local != null &&
          local.idNuvem == null &&
          await _senhaConfere(local, senha);
      if (!antiga) throw _credenciaisInvalidas;
      return _levarParaNuvem(local, senha);
    } on FalhaNuvem catch (falha) {
      throw _paraErro(falha);
    }
    return _vincular(local, idNuvem, emailNormalizado, senha);
  }

  /// Entrada só com o banco do aparelho: sem nuvem configurada ou sem
  /// internet.
  Future<Conta> _entrarNoAparelho(
    LinhaUsuario? usuario,
    String senha, {
    bool semInternet = false,
  }) async {
    // Aqui as contas são só deste aparelho, então dizer qual dos dois está
    // errado ajuda a pessoa sem expor nada a desconhecidos.
    if (usuario == null) {
      throw ErroConta(
        semInternet
            ? 'Sem internet, só dá para entrar em contas que já foram usadas '
                  'neste aparelho. Conecte-se e tente de novo.'
            : 'Não há conta com este e-mail neste aparelho. Confira se '
                  'digitou certo.',
      );
    }
    if (usuario.esquemaSenha == EsquemaSenha.nenhuma) {
      throw const ErroConta(
        'Você entra nesta conta com o Google, e isso precisa de internet. '
        'Conecte-se e tente de novo.',
      );
    }
    if (!await _senhaConfere(usuario, senha)) {
      throw const ErroConta('Senha incorreta.');
    }
    await _conectar(usuario.id);
    return _paraConta(usuario);
  }

  /// Leva para a nuvem uma conta criada antes da conta online.
  Future<Conta> _levarParaNuvem(LinhaUsuario usuario, String senha) async {
    final String idNuvem;
    try {
      idNuvem = await _nuvem.criarConta(
        nome: usuario.nome,
        email: usuario.email,
        senha: senha,
      );
    } on EmailJaCadastrado {
      // Já existe conta online com este e-mail e outra senha.
      throw _credenciaisInvalidas;
    } on FalhaNuvem catch (falha) {
      throw _paraErro(falha);
    }
    final atualizado =
        await (_banco.update(
          _banco.usuarios,
        )..where((u) => u.id.equals(usuario.id))).writeReturning(
          UsuariosCompanion(
            idNuvem: Value(idNuvem),
            // Força o envio do perfil na próxima sincronização.
            perfilEnviadoEm: const Value(null),
          ),
        );
    await _conectar(usuario.id);
    return _paraConta(atualizado.single);
  }

  /// Liga a conta da nuvem ao banco do aparelho, criando a linha local quando
  /// é a primeira vez neste aparelho. O progresso vem na sincronização.
  ///
  /// Sem [senha], a pessoa entrou pelo Google: a senha que já estava no
  /// aparelho, se houver, continua como está.
  Future<Conta> _vincular(
    LinhaUsuario? local,
    String idNuvem,
    String email, [
    String? senha,
  ]) async {
    local ??= await (_banco.select(
      _banco.usuarios,
    )..where((u) => u.idNuvem.equals(idNuvem))).getSingleOrNull();

    if (local == null) {
      final RetratoConta? retrato;
      try {
        retrato = await _nuvem.baixar(idNuvem);
      } on FalhaNuvem catch (falha) {
        throw _paraErro(falha);
      }
      final perfil = retrato.perfil;
      final protegida = senha == null ? semSenha : await protegerSenha(senha);
      final usuario = await _banco.transaction(() async {
        final usuario = await _banco
            .into(_banco.usuarios)
            .insertReturning(
              UsuariosCompanion.insert(
                nome:
                    perfil?.nome ??
                    retrato!.nomeCadastro ??
                    email.split('@').first,
                email: email,
                hashSenha: protegida.hash,
                salSenha: protegida.sal,
                esquemaSenha: protegida.esquema,
                foto: Value(perfil?.foto),
                consentimentoLgpdEm: Value(perfil?.consentimentoLgpdEm),
                versaoPrivacidade: Value(perfil?.versaoPrivacidade),
                idNuvem: Value(idNuvem),
                perfilAtualizadoEm: Value(perfil?.atualizadoEm),
                perfilEnviadoEm: Value(perfil?.atualizadoEm),
              ),
            );
        for (final MapEntry(key: rede, value: link)
            in perfil?.redes.entries ??
                const <MapEntry<RedeSocial, String>>[]) {
          await _banco
              .into(_banco.redesSociais)
              .insert(
                RedesSociaisCompanion.insert(
                  usuarioId: usuario.id,
                  rede: rede,
                  link: link,
                ),
              );
        }
        await concluirOnboarding();
        return usuario;
      });
      await _conectar(usuario.id);
      return _paraConta(usuario);
    }

    // A senha pode ter mudado em outro aparelho: a cópia local acompanha,
    // para a entrada sem internet continuar funcionando.
    final protegida = senha == null || await _senhaConfere(local, senha)
        ? null
        : await protegerSenha(senha);
    final atualizado =
        await (_banco.update(
          _banco.usuarios,
        )..where((u) => u.id.equals(local!.id))).writeReturning(
          UsuariosCompanion(
            idNuvem: Value(idNuvem),
            // Conta antiga ligada agora a uma conta online já existente: o
            // perfil daqui vai junto, e na nuvem vale o mais recente.
            perfilEnviadoEm: local.idNuvem == idNuvem
                ? const Value.absent()
                : const Value(null),
            hashSenha: Value.absentIfNull(protegida?.hash),
            salSenha: Value.absentIfNull(protegida?.sal),
            esquemaSenha: Value.absentIfNull(protegida?.esquema),
          ),
        );
    await _conectar(local.id);
    return _paraConta(atualizado.single);
  }

  /// Grava o perfil inteiro: foto nula e redes ausentes são apagadas.
  Future<Conta> atualizarPerfil(
    int contaId, {
    required String nome,
    required String email,
    required Uint8List? foto,
    required Map<RedeSocial, String> redes,
  }) {
    final emailNormalizado = normalizarEmail(email);
    return _banco.transaction(() async {
      final dono = await _buscar(emailNormalizado);
      if (dono != null && dono.id != contaId) throw _emailRepetido;
      final atual = await (_banco.select(
        _banco.usuarios,
      )..where((u) => u.id.equals(contaId))).getSingleOrNull();
      // Trocar o e-mail online exige confirmação por e-mail (#47).
      if (atual?.idNuvem != null && atual!.email != emailNormalizado) {
        throw const ErroConta(
          'Por enquanto, o e-mail de uma conta online não pode ser trocado.',
        );
      }

      final alteradas =
          await (_banco.update(
            _banco.usuarios,
          )..where((u) => u.id.equals(contaId))).writeReturning(
            UsuariosCompanion(
              nome: Value(nome.trim()),
              email: Value(emailNormalizado),
              foto: Value(foto),
              perfilAtualizadoEm: Value(aoSegundo(DateTime.now())),
            ),
          );
      if (alteradas.isEmpty) {
        throw const ErroConta('Conta não encontrada neste aparelho.');
      }
      await (_banco.delete(
        _banco.redesSociais,
      )..where((r) => r.usuarioId.equals(contaId))).go();
      for (final MapEntry(key: rede, value: link) in redes.entries) {
        await _banco
            .into(_banco.redesSociais)
            .insert(
              RedesSociaisCompanion.insert(
                usuarioId: contaId,
                rede: rede,
                link: link,
              ),
            );
      }
      return _paraConta(alteradas.single);
    });
  }

  /// Registra ou atualiza a confirmação do Aviso de Privacidade (LGPD) para
  /// contas criadas antes da versão 5 do banco.
  Future<Conta> registrarConsentimento(
    int contaId, {
    String versao = versaoAvisoPrivacidade,
  }) async {
    final alteradas =
        await (_banco.update(
          _banco.usuarios,
        )..where((u) => u.id.equals(contaId))).writeReturning(
          UsuariosCompanion(
            consentimentoLgpdEm: Value(aoSegundo(DateTime.now())),
            versaoPrivacidade: Value(versao),
            perfilAtualizadoEm: Value(aoSegundo(DateTime.now())),
          ),
        );
    if (alteradas.isEmpty) {
      throw const ErroConta('Conta não encontrada neste aparelho.');
    }
    return _paraConta(alteradas.single);
  }

  /// Elimina definitivamente a conta e todos os dados vinculados (sessão,
  /// foto, redes, lições, quizzes e conquistas) via ON DELETE CASCADE
  /// (LGPD, Art. 18, VI e IX). Conta online é apagada antes na nuvem: sem
  /// internet, nada é apagado, para não sobrar cópia no servidor.
  Future<void> excluirConta(int contaId) async {
    final usuario = await (_banco.select(
      _banco.usuarios,
    )..where((u) => u.id.equals(contaId))).getSingleOrNull();
    if (usuario?.idNuvem case final idNuvem?) {
      if (!_nuvem.ativa) {
        throw const ErroConta(
          'Esta conta também está online, e este app não está ligado à '
          'conta online. Exclua pelo app publicado.',
        );
      }
      await _naNuvem(
        () => _nuvem.excluirConta(idNuvem),
        semInternet:
            'Para excluir a conta também do servidor, conecte-se à internet '
            'e tente de novo.',
      );
    }
    return _banco.transaction(() async {
      await (_banco.delete(
        _banco.usuarios,
      )..where((u) => u.id.equals(contaId))).go();
    });
  }

  Future<void> sair() async {
    try {
      await _nuvem.sair();
    } on FalhaNuvem {
      // Sem internet a sessão online some só deste aparelho, o que basta.
    }
    await _banco.delete(_banco.sessoes).go();
  }

  Future<bool> _senhaConfere(LinhaUsuario usuario, String senha) =>
      senhaConfere(senha, (
        hash: usuario.hashSenha,
        sal: usuario.salSenha,
        esquema: usuario.esquemaSenha,
      ));

  /// Roda uma operação na nuvem trocando as falhas por mensagens para a tela.
  Future<T> _naNuvem<T>(
    Future<T> Function() operacao, {
    required String semInternet,
  }) async {
    try {
      return await operacao();
    } on SemInternet {
      throw ErroConta(semInternet);
    } on FalhaNuvem catch (falha) {
      throw _paraErro(falha);
    }
  }

  static ErroConta _paraErro(FalhaNuvem falha) => switch (falha) {
    SemInternet() => const ErroConta(
      'Sem conexão com a internet. Tente de novo.',
    ),
    CredenciaisInvalidas() => _credenciaisInvalidas,
    EmailJaCadastrado() => _emailRepetido,
    EmailNaoConfirmado(:final codigoEnviado) => ConfirmacaoNecessaria(
      codigoEnviado: codigoEnviado,
    ),
    CodigoInvalido() => const ErroConta(
      'Código errado ou vencido. Confira os números ou peça outro código.',
    ),
    SemSessao() => const ErroConta(
      'Sua sessão online terminou. Saia e entre de novo na conta.',
    ),
    RecusaNuvem(:final mensagem) => ErroConta(mensagem),
  };

  Future<LinhaUsuario?> _buscar(String email) {
    final consulta = _banco.select(_banco.usuarios)
      ..where((u) => u.email.equals(email));
    return consulta.getSingleOrNull();
  }

  Future<void> _conectar(int usuarioId) {
    return _banco
        .into(_banco.sessoes)
        .insertOnConflictUpdate(
          SessoesCompanion.insert(id: const Value(1), usuarioId: usuarioId),
        );
  }

  Future<Conta> _paraConta(LinhaUsuario usuario) async {
    final consulta = _banco.select(_banco.redesSociais)
      ..where((r) => r.usuarioId.equals(usuario.id));
    return Conta(
      id: usuario.id,
      nome: usuario.nome,
      email: usuario.email,
      foto: usuario.foto,
      redes: {for (final linha in await consulta.get()) linha.rede: linha.link},
      consentimentoLgpdEm: usuario.consentimentoLgpdEm,
      versaoPrivacidade: usuario.versaoPrivacidade,
      idNuvem: usuario.idNuvem,
    );
  }
}
