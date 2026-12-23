import '../../dominio/nuvem.dart';
import '../../dominio/painel.dart';

/// Usada quando o app foi gerado sem a configuração do Supabase (sem `.env`):
/// tudo funciona só no aparelho, como antes da conta online.
class NuvemDesligada implements ServicoNuvem {
  const NuvemDesligada();

  @override
  bool get ativa => false;

  @override
  String? get usuarioConectado => null;

  Never _indisponivel() =>
      throw StateError('A conta online não está configurada neste app.');

  @override
  Future<String> criarConta({
    required String nome,
    required String email,
    required String senha,
  }) async => _indisponivel();

  @override
  Future<String> entrar({required String email, required String senha}) async =>
      _indisponivel();

  @override
  Future<String> confirmarEmail({
    required String email,
    required String senha,
    required String codigo,
  }) async => _indisponivel();

  @override
  Future<void> reenviarConfirmacao(String email) async => _indisponivel();

  @override
  Future<void> enviarCodigoSenha(String email) async => _indisponivel();

  @override
  Future<void> confirmarCodigoSenha({
    required String email,
    required String codigo,
  }) async => _indisponivel();

  @override
  Future<String> trocarSenha(String senha) async => _indisponivel();

  @override
  Future<bool> googleLigado() async => false;

  @override
  Future<void> abrirGoogle() async => _indisponivel();

  @override
  Stream<void> get voltasDoGoogle => const Stream.empty();

  @override
  Future<UsuarioNuvem?> receberVoltaDoGoogle() async => null;

  @override
  Future<void> sair() async {}

  @override
  Future<RetratoConta> baixar(String usuario) async => _indisponivel();

  @override
  Future<void> enviarPerfil(String usuario, PerfilNuvem perfil) async =>
      _indisponivel();

  @override
  Future<void> enviarProgresso(
    String usuario,
    ProgressoNuvem progresso,
  ) async => _indisponivel();

  @override
  Future<void> excluirConta(String usuario) async => _indisponivel();

  @override
  bool get administrador => false;

  @override
  Future<List<AlunoPainel>> alunos() async => _indisponivel();
}
