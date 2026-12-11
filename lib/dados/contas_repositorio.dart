import 'package:drift/drift.dart';

import '../dominio/conta.dart';
import '../dominio/rede_social.dart';
import 'banco/banco.dart';
import 'protetor_senha.dart';

/// Cria contas e controla quem está conectado, tudo no banco local.
class ContasRepositorio {
  ContasRepositorio(this._banco);

  final Banco _banco;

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

  /// Cria a conta e já entra nela.
  Future<Conta> criar({
    required String nome,
    required String email,
    required String senha,
  }) async {
    final emailNormalizado = normalizarEmail(email);
    if (await _buscar(emailNormalizado) != null) {
      throw const ErroConta('Já existe uma conta com este e-mail.');
    }

    final protegida = await protegerSenha(senha);
    return _banco.transaction(() async {
      final usuario = await _banco
          .into(_banco.usuarios)
          .insertReturning(
            UsuariosCompanion.insert(
              nome: nome.trim(),
              email: emailNormalizado,
              hashSenha: protegida.hash,
              salSenha: protegida.sal,
              esquemaSenha: protegida.esquema,
            ),
          );
      await _conectar(usuario.id);
      return _paraConta(usuario);
    });
  }

  Future<Conta> entrar({required String email, required String senha}) async {
    final usuario = await _buscar(normalizarEmail(email));
    final correta =
        usuario != null &&
        await senhaConfere(senha, (
          hash: usuario.hashSenha,
          sal: usuario.salSenha,
          esquema: usuario.esquemaSenha,
        ));
    if (!correta) throw const ErroConta('E-mail ou senha incorretos.');

    await _conectar(usuario.id);
    return _paraConta(usuario);
  }

  /// Grava o perfil inteiro: foto nula e redes ausentes são apagadas.
  Future<Conta> atualizarPerfil(
    int contaId, {
    required String nome,
    required Uint8List? foto,
    required Map<RedeSocial, String> redes,
  }) {
    return _banco.transaction(() async {
      final alteradas =
          await (_banco.update(
            _banco.usuarios,
          )..where((u) => u.id.equals(contaId))).writeReturning(
            UsuariosCompanion(nome: Value(nome.trim()), foto: Value(foto)),
          );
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
    );
  }
}
