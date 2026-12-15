import 'package:drift/drift.dart';

import '../dominio/conta.dart';
import '../dominio/privacidade.dart';
import '../dominio/rede_social.dart';
import 'banco/banco.dart';
import 'protetor_senha.dart';

/// Cria contas, controla sessão, onboarding e direitos LGPD no banco local.
class ContasRepositorio {
  ContasRepositorio(this._banco);

  static const _emailRepetido = ErroConta(
    'Já existe uma conta com este e-mail.',
  );

  final Banco _banco;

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

  /// Cria a conta registrando o consentimento LGPD e já entra nela.
  Future<Conta> criar({
    required String nome,
    required String email,
    required String senha,
    String versaoPrivacidade = versaoAvisoPrivacidade,
  }) async {
    final emailNormalizado = normalizarEmail(email);
    // Verificação rápida antes do hash custoso; repetida na transação abaixo.
    if (await _buscar(emailNormalizado) != null) throw _emailRepetido;

    final protegida = await protegerSenha(senha);
    return _banco.transaction(() async {
      if (await _buscar(emailNormalizado) != null) throw _emailRepetido;
      final usuario = await _banco
          .into(_banco.usuarios)
          .insertReturning(
            UsuariosCompanion.insert(
              nome: nome.trim(),
              email: emailNormalizado,
              hashSenha: protegida.hash,
              salSenha: protegida.sal,
              esquemaSenha: protegida.esquema,
              consentimentoLgpdEm: Value(DateTime.now()),
              versaoPrivacidade: Value(versaoPrivacidade),
            ),
          );
      await _conectar(usuario.id);
      await concluirOnboarding();
      return _paraConta(usuario);
    });
  }

  Future<Conta> entrar({required String email, required String senha}) async {
    final usuario = await _buscar(normalizarEmail(email));
    // As contas são só deste aparelho, então dizer qual dos dois está errado
    // ajuda a pessoa sem expor nada a desconhecidos.
    if (usuario == null) {
      throw const ErroConta(
        'Não há conta com este e-mail neste aparelho. Confira se digitou certo.',
      );
    }
    final correta = await senhaConfere(senha, (
      hash: usuario.hashSenha,
      sal: usuario.salSenha,
      esquema: usuario.esquemaSenha,
    ));
    if (!correta) throw const ErroConta('Senha incorreta.');

    await _conectar(usuario.id);
    return _paraConta(usuario);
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

      final alteradas =
          await (_banco.update(
            _banco.usuarios,
          )..where((u) => u.id.equals(contaId))).writeReturning(
            UsuariosCompanion(
              nome: Value(nome.trim()),
              email: Value(emailNormalizado),
              foto: Value(foto),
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
            consentimentoLgpdEm: Value(DateTime.now()),
            versaoPrivacidade: Value(versao),
          ),
        );
    if (alteradas.isEmpty) {
      throw const ErroConta('Conta não encontrada neste aparelho.');
    }
    return _paraConta(alteradas.single);
  }

  /// Elimina definitivamente a conta e todos os dados vinculados (sessão,
  /// foto, redes, lições, quizzes e conquistas) via ON DELETE CASCADE
  /// (LGPD, Art. 18, VI e IX).
  Future<void> excluirConta(int contaId) {
    return _banco.transaction(() async {
      await (_banco.delete(
        _banco.usuarios,
      )..where((u) => u.id.equals(contaId))).go();
    });
  }

  Future<void> sair() => _banco.delete(_banco.sessoes).go();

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
    );
  }
}
