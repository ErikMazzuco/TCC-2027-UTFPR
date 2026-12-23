import 'package:plataforma_fitness/dados/nuvem/volta_do_google.dart';
import 'package:plataforma_fitness/dominio/nuvem.dart';
import 'package:plataforma_fitness/dominio/painel.dart';

/// Conta online em memória, com as mesmas regras do banco do Supabase: cada
/// usuário só vê os próprios dados, o progresso só cresce e no perfil vale a
/// edição mais recente. Vários "aparelhos" podem dividir a mesma instância
/// por meio de [aparelho].
class ServidorFalso {
  /// A senha é nula em quem só entrou pelo Google.
  final _usuarios = <String, ({String id, String? senha, String nome})>{};
  final perfis = <String, PerfilNuvem>{};
  final progresso = <String, ProgressoNuvem>{};

  /// Contas marcadas como administrador (no Supabase, app_metadata.papel).
  final admins = <String>{};
  final _criadoEm = <String, DateTime>{};

  /// Como a opção "Confirm email" do Supabase.
  bool exigeConfirmacao = false;
  final _semConfirmar = <String>{};

  /// Como a opção "Enable Sign in with Google" do Supabase.
  bool google = true;

  /// Último código enviado para cada e-mail, como numa caixa de entrada.
  final codigos = <String, String>{};
  var _proximoCodigo = 100001;

  void _enviarCodigo(String email) => codigos[email] = '${_proximoCodigo++}';

  void _usarCodigo(String email, String codigo) {
    if (codigos[email] != codigo) throw const CodigoInvalido();
    codigos.remove(email);
  }

  void _trocarSenha(String email, String senha) {
    final u = _usuarios[email]!;
    _usuarios[email] = (id: u.id, senha: senha, nome: u.nome);
  }

  /// Como no Supabase: o e-mail do Google já vem provado, então quem tem conta
  /// com ele continua nela. Uma senha nunca confirmada deixa de valer.
  String _entrarComGoogle(String email, String nome) {
    final atual = _usuarios[email];
    if (_semConfirmar.remove(email)) {
      _usuarios[email] = (id: atual!.id, senha: null, nome: atual.nome);
    }
    if (atual != null) return atual.id;
    final id = 'usuario-${_proximo++}';
    _usuarios[email] = (id: id, senha: null, nome: nome);
    _criadoEm[id] = DateTime(2026, 12, 1);
    return id;
  }

  var _proximo = 1;

  bool contaExiste(String id) => _usuarios.values.any((u) => u.id == id);

  NuvemFalsa aparelho() => NuvemFalsa._(this);
}

class NuvemFalsa implements ServicoNuvem {
  NuvemFalsa._(this._servidor);

  final ServidorFalso _servidor;

  /// Sem internet, toda operação falha com [SemInternet].
  bool online = true;

  final _volta = VoltaDoGoogle();
  String? _emailDoGoogle;

  /// Quantas vezes o app abriu a página do Google.
  int paginasDoGoogle = 0;

  /// A pessoa escolheu a conta na página do Google e voltou para o app.
  void voltarDoGoogle({required String email, String nome = 'Ana Lima'}) {
    _volta.reconhecer(Uri.parse('app://entrar?code=123'));
    usuarioConectado = _servidor._entrarComGoogle(email, nome);
    _emailDoGoogle = email;
    _volta.deuCerto();
  }

  /// A pessoa tocou em cancelar na página do Google.
  void desistirDoGoogle() => _volta
    ..reconhecer(Uri.parse('app://entrar?error=access_denied'))
    ..falhou(const RecusaNuvem('A entrada com o Google não foi concluída.'));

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
    if (_servidor._semConfirmar.contains(email)) {
      // Como no Supabase: manda outro código e mantém a primeira senha.
      _servidor._enviarCodigo(email);
      throw const EmailNaoConfirmado(codigoEnviado: true);
    }
    if (_servidor._usuarios.containsKey(email)) {
      throw const EmailJaCadastrado();
    }
    final id = 'usuario-${_servidor._proximo++}';
    _servidor._usuarios[email] = (id: id, senha: senha, nome: nome);
    _servidor._criadoEm[id] = DateTime(2026, 12, 1);
    if (_servidor.exigeConfirmacao) {
      _servidor._semConfirmar.add(email);
      _servidor._enviarCodigo(email);
      throw const EmailNaoConfirmado(codigoEnviado: true);
    }
    return usuarioConectado = id;
  }

  @override
  Future<String> entrar({required String email, required String senha}) async {
    _exigirRede();
    final usuario = _servidor._usuarios[email];
    if (usuario == null || usuario.senha != senha) {
      throw const CredenciaisInvalidas();
    }
    if (_servidor._semConfirmar.contains(email)) {
      throw const EmailNaoConfirmado();
    }
    return usuarioConectado = usuario.id;
  }

  @override
  Future<String> confirmarEmail({
    required String email,
    required String senha,
    required String codigo,
  }) async {
    _exigirRede();
    _servidor
      .._usarCodigo(email, codigo)
      .._semConfirmar.remove(email)
      .._trocarSenha(email, senha);
    return usuarioConectado = _servidor._usuarios[email]!.id;
  }

  @override
  Future<void> reenviarConfirmacao(String email) async {
    _exigirRede();
    if (_servidor._semConfirmar.contains(email)) _servidor._enviarCodigo(email);
  }

  @override
  Future<void> enviarCodigoSenha(String email) async {
    _exigirRede();
    if (_servidor._usuarios.containsKey(email)) _servidor._enviarCodigo(email);
  }

  @override
  Future<void> confirmarCodigoSenha({
    required String email,
    required String codigo,
  }) async {
    _exigirRede();
    _servidor
      .._usarCodigo(email, codigo)
      .._semConfirmar.remove(email);
    usuarioConectado = _servidor._usuarios[email]!.id;
  }

  @override
  Future<String> trocarSenha(String senha) async {
    _exigirRede();
    final id = usuarioConectado;
    if (id == null) throw const SemSessao();
    final email = _servidor._usuarios.entries
        .singleWhere((e) => e.value.id == id)
        .key;
    _servidor._trocarSenha(email, senha);
    return id;
  }

  @override
  Future<bool> googleLigado() async => online && _servidor.google;

  @override
  Future<void> abrirGoogle() async {
    _exigirRede();
    paginasDoGoogle++;
  }

  @override
  Stream<void> get voltasDoGoogle => _volta.avisos;

  @override
  Future<UsuarioNuvem?> receberVoltaDoGoogle() async {
    if (!await _volta.receber()) return null;
    return (id: usuarioConectado!, email: _emailDoGoogle!);
  }

  @override
  Future<void> sair() async {
    _volta.descartar();
    usuarioConectado = null;
  }

  @override
  Future<RetratoConta> baixar(String usuario) async {
    _exigirSessao(usuario);
    return RetratoConta(
      perfil: _servidor.perfis[usuario],
      progresso: _servidor.progresso[usuario] ?? const ProgressoNuvem(),
      nomeCadastro: _servidor._usuarios.values
          .where((u) => u.id == usuario)
          .firstOrNull
          ?.nome,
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
        if (!_servidor.admins.contains(u.id) &&
            !_servidor._semConfirmar.contains(email))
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
