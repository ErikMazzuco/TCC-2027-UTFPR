import 'package:material_ui/material_ui.dart';

import '../../dados/contas_repositorio.dart';
import '../../dominio/conta.dart';
import '../formulario.dart';
import '../onboarding/tela_onboarding.dart';
import '../privacidade/tela_privacidade.dart';
import 'campo_senha.dart';
import 'estrutura_acesso.dart';
import 'tela_confirmar_email.dart';
import 'tela_criar_conta.dart';
import 'tela_recuperar_senha.dart';

class TelaLogin extends StatefulWidget {
  const TelaLogin({
    super.key,
    required this.contas,
    required this.aoEntrar,
    this.emailInicial,
  });

  final ContasRepositorio contas;
  final ValueChanged<Conta> aoEntrar;
  final String? emailInicial;

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> with EnvioDeFormulario {
  late final _email = TextEditingController(text: widget.emailInicial);
  final _senha = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  void _entrar() {
    enviar(() async {
      try {
        final conta = await widget.contas.entrar(
          email: _email.text,
          senha: _senha.text,
        );
        if (mounted) widget.aoEntrar(conta);
      } on ConfirmacaoNecessaria catch (pendente) {
        await _abrirAcesso(
          TelaConfirmarEmail(
            contas: widget.contas,
            email: _email.text,
            senha: _senha.text,
            codigoEnviado: pendente.codigoEnviado,
          ),
        );
      }
    });
  }

  /// Abre uma tela que termina com a pessoa dentro da conta (ou volta sem).
  Future<void> _abrirAcesso(Widget tela) async {
    if (!mounted) return;
    final conta = await Navigator.of(context)
        .push(MaterialPageRoute<Conta>(builder: (_) => tela));
    if (conta != null && mounted) widget.aoEntrar(conta);
  }

  void _criarConta() => _abrirAcesso(TelaCriarConta(contas: widget.contas));

  void _recuperarSenha() => _abrirAcesso(
    TelaRecuperarSenha(contas: widget.contas, emailInicial: _email.text),
  );

  void _abrirPrivacidade() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const TelaPrivacidade.aviso()),
    );
  }

  void _reverOnboarding() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => TelaOnboarding(
          rotuloFinal: 'Voltar ao login',
          contaOnline: widget.contas.nuvemAtiva,
          aoConcluir: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return EstruturaAcesso(
      titulo: 'Entrar',
      descricao: 'Acesse sua trilha de aprendizagem.',
      formulario: Form(
        key: formulario,
        autovalidateMode: modoValidacao,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _email,
                decoration: const InputDecoration(
                  labelText: 'E-mail',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                autofillHints: const [AutofillHints.email],
                validator: validarEmail,
              ),
              const SizedBox(height: 16),
              CampoSenha(
                rotulo: 'Senha',
                controlador: _senha,
                validar: (senha) =>
                    (senha ?? '').isEmpty ? 'Digite sua senha' : null,
                aoConcluir: _entrar,
              ),
              // Sem a conta online não há como enviar o código.
              if (widget.contas.nuvemAtiva) ...[
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: enviando ? null : _recuperarSenha,
                    child: const Text('Esqueci minha senha'),
                  ),
                ),
                const SizedBox(height: 8),
              ] else
                const SizedBox(height: 24),
              BotaoEnviar(
                texto: 'Entrar',
                enviando: enviando,
                erro: erro,
                aoEnviar: _entrar,
              ),
              const SizedBox(height: 20),
              const Text('Primeira vez aqui?', textAlign: TextAlign.center),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: enviando ? null : _criarConta,
                child: const Text('Criar conta'),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                children: [
                  TextButton(
                    onPressed: enviando ? null : _reverOnboarding,
                    child: const Text('Conhecer o app'),
                  ),
                  TextButton(
                    onPressed: enviando ? null : _abrirPrivacidade,
                    child: const Text('Privacidade (LGPD)'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
