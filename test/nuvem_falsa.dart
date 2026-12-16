import 'package:plataforma_fitness/dominio/nuvem.dart';
import 'package:plataforma_fitness/dominio/painel.dart';

/// Conta online em memória, com as mesmas regras do banco do Supabase: cada
/// usuário só vê os próprios dados, o progresso só cresce e no perfil vale a
/// edição mais recente. Vários "aparelhos" podem dividir a mesma instância
/// por meio de [aparelho].
class ServidorFalso {
  final _usuarios = <String, ({String id, String senha, String nome})>{};
  final perfis = <String, PerfilNuvem>{};
  final progresso = <String, ProgressoNuvem>{};

  /// Contas marcadas como administrador (no Supabase, app_metadata.papel).
  final admins = <String>{};
  final _criadoEm = <String, DateTime>{};
  var _proximo = 1;

  bool contaExiste(String id) => _usuarios.values.any((u) => u.id == id);

  NuvemFalsa aparelho() => NuvemFalsa._(this);
}

class NuvemFalsa implements ServicoNuvem {
  NuvemFalsa._(this._servidor);

  final ServidorFalso _servidor;

  /// Sem internet, toda operação falha com [SemInternet].
  bool online = true;

  @override
  bool get ativa => true;

  @override
  String? usuarioConectado;

  void _exigirRede() {
    if (!online) throw const SemInternet();
  }

  void _exigirSessao(String usuario) {
    _exigirRede();
    if (usuarioConectado != usuario) throw const SemSessao();
  }

  @override
  Future<String> criarConta({
    required String nome,
    required String email,
    required String senha,
  }) async {
    _exigirRede();
    if (_servidor._usuarios.containsKey(email)) {
      throw const EmailJaCadastrado();
    }
    final id = 'usuario-${_servidor._proximo++}';
    _servidor._usuarios[email] = (id: id, senha: senha, nome: nome);
    _servidor._criadoEm[id] = DateTime(2026, 12, 1);
    return usuarioConectado = id;
  }

  @override
  Future<String> entrar({required String email, required String senha}) async {
    _exigirRede();
    final usuario = _servidor._usuarios[email];
    if (usuario == null || usuario.senha != senha) {
      throw const CredenciaisInvalidas();
    }
    return usuarioConectado = usuario.id;
  }

  @override
  Future<void> sair() async {
    usuarioConectado = null;
  }

  @override
  Future<RetratoConta> baixar(String usuario) async {
    _exigirSessao(usuario);
    return RetratoConta(
      perfil: _servidor.perfis[usuario],
      progresso: _servidor.progresso[usuario] ?? const ProgressoNuvem(),
    );
  }

  @override
  Future<void> enviarPerfil(String usuario, PerfilNuvem perfil) async {
    _exigirSessao(usuario);
    final atual = _servidor.perfis[usuario];
    if (atual == null || !perfil.atualizadoEm.isBefore(atual.atualizadoEm)) {
      _servidor.perfis[usuario] = perfil;
    }
  }

  @override
  Future<void> enviarProgresso(String usuario, ProgressoNuvem progresso) async {
    _exigirSessao(usuario);
    _servidor.progresso[usuario] =
        (_servidor.progresso[usuario] ?? const ProgressoNuvem()).juntar(
          progresso,
        );
  }

  @override
  Future<void> excluirConta(String usuario) async {
    _exigirSessao(usuario);
    _servidor._usuarios.removeWhere((_, u) => u.id == usuario);
    _servidor.perfis.remove(usuario);
    _servidor.progresso.remove(usuario);
    usuarioConectado = null;
  }

  @override
  bool get administrador => _servidor.admins.contains(usuarioConectado);

  @override
  Future<List<AlunoPainel>> alunos() async {
    _exigirRede();
    // Como a função painel_alunos(): quem não é admin é recusado no servidor.
    if (!administrador) {
      throw const RecusaNuvem('Acesso restrito ao administrador.');
    }
    return [
      for (final MapEntry(key: email, value: u) in _servidor._usuarios.entries)
        if (!_servidor.admins.contains(u.id))
          AlunoPainel(
            idNuvem: u.id,
            nome: _servidor.perfis[u.id]?.nome ?? u.nome,
            email: email,
            criadoEm: _servidor._criadoEm[u.id]!,
            ultimoAcesso: null,
            progresso: _servidor.progresso[u.id] ?? const ProgressoNuvem(),
          ),
    ]..sort((a, b) => a.nome.toLowerCase().compareTo(b.nome.toLowerCase()));
  }
}
