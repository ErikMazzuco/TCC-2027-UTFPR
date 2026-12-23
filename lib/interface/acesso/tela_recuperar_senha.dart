import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../dados/contas_repositorio.dart';
import '../../dominio/conta.dart';
import '../formulario.dart';
import 'campo_senha.dart';
import 'estrutura_acesso.dart';
import 'formulario_codigo.dart';

enum _Etapa { email, codigo, senha }

/// "Esqueci minha senha" (#47): e-mail, código e senha nova. Ao terminar,
/// fecha devolvendo a [Conta], já com a sessão aberta.
class TelaRecuperarSenha extends StatefulWidget {
  const TelaRecuperarSenha({
    super.key,
    required this.contas,
    this.emailInicial = '',
  });

  final ContasRepositorio contas;
  final String emailInicial;

  @override
  State<TelaRecuperarSenha> createState() => _TelaRecuperarSenhaState();
}

class _TelaRecuperarSenhaState extends State<TelaRecuperarSenha> {
  late final _email = TextEditingController(text: widget.emailInicial);
  _Etapa _etapa = _Etapa.email;
  bool _codigoEnviado = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _pedirCodigo({required bool enviado}) => setState(() {
    _codigoEnviado = enviado;
    _etapa = _Etapa.codigo;
  });

  void _aoVoltar(bool saiu, Conta? conta) {
    if (!saiu) {
      setState(() => _etapa = _Etapa.email);
    } else if (conta == null && _etapa == _Etapa.senha) {
      // Desistiu depois do código: a sessão que ele abriu não pode ficar.
      unawaited(widget.contas.sair());
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = normalizarEmail(_email.text);
    final (titulo, descricao, formulario) = switch (_etapa) {
      _Etapa.email => (
        'Esqueci minha senha',
        'Enviamos um código para o e-mail da sua conta.',
        _PedirCodigo(
          email: _email,
          aoEnviar: () async {
            await widget.contas.enviarCodigoSenha(_email.text);
            if (mounted) _pedirCodigo(enviado: true);
          },
          aoTerCodigo: () => _pedirCodigo(enviado: false),
        ),
      ),
      _Etapa.codigo => (
        'Digite o código',
        // Não afirma que a conta existe: o servidor também não diz.
        _codigoEnviado
            ? 'Se houver uma conta com $email, o código chega em instantes.'
            : 'Digite o último código que enviamos para $email.',
        FormularioCodigo(
          codigoEnviado: _codigoEnviado,
          aoReenviar: () => widget.contas.enviarCodigoSenha(email),
          aoConfirmar: (codigo) async {
            await widget.contas.confirmarCodigoSenha(
              email: email,
              codigo: codigo,
            );
            if (mounted) setState(() => _etapa = _Etapa.senha);
          },
        ),
      ),
      _Etapa.senha => (
        'Crie uma senha nova',
        'Ela passa a valer em todos os seus aparelhos.',
        _SenhaNova(
          aoSalvar: (senha) async {
            final conta = await widget.contas.redefinirSenha(
              email: email,
              senha: senha,
            );
            if (context.mounted) Navigator.of(context).pop(conta);
          },
        ),
      ),
    };

    return PopScope<Conta>(
      // Na etapa do código, voltar corrige o e-mail em vez de sair.
      canPop: _etapa != _Etapa.codigo,
      onPopInvokedWithResult: _aoVoltar,
      child: EstruturaAcesso(
        titulo: titulo,
        descricao: descricao,
        mostrarVoltar: true,
        formulario: formulario,
      ),
    );
  }
}

class _PedirCodigo extends StatefulWidget {
  const _PedirCodigo({
    required this.email,
    required this.aoEnviar,
    required this.aoTerCodigo,
  });

  final TextEditingController email;
  final Future<void> Function() aoEnviar;
  final VoidCallback aoTerCodigo;

  @override
  State<_PedirCodigo> createState() => _PedirCodigoState();
}

class _PedirCodigoState extends State<_PedirCodigo> with EnvioDeFormulario {
  void _enviar() => enviar(widget.aoEnviar);

  void _jaTenho() {
    if (formulario.currentState!.validate()) {
      widget.aoTerCodigo();
    } else {
      setState(() => jaTentouEnviar = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formulario,
      autovalidateMode: modoValidacao,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: widget.email,
            decoration: const InputDecoration(
              labelText: 'E-mail',
              prefixIcon: Icon(Icons.mail_outline),
            ),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autocorrect: false,
            autofillHints: const [AutofillHints.email],
            validator: validarEmail,
            onFieldSubmitted: (_) => _enviar(),
          ),
          const SizedBox(height: 24),
          BotaoEnviar(
            texto: 'Enviar código',
            enviando: enviando,
            erro: erro,
            aoEnviar: _enviar,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: enviando ? null : _jaTenho,
            child: const Text('Já tenho um código'),
          ),
        ],
      ),
    );
  }
}

class _SenhaNova extends StatefulWidget {
  const _SenhaNova({required this.aoSalvar});

  final Future<void> Function(String senha) aoSalvar;

  @override
  State<_SenhaNova> createState() => _SenhaNovaState();
}

class _SenhaNovaState extends State<_SenhaNova> with EnvioDeFormulario {
  final _senha = TextEditingController();
  final _confirmacao = TextEditingController();

  @override
  void dispose() {
    _senha.dispose();
    _confirmacao.dispose();
    super.dispose();
  }

  void _salvar() => enviar(() => widget.aoSalvar(_senha.text));

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formulario,
      autovalidateMode: modoValidacao,
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CampoSenha(
              rotulo: 'Senha nova',
              ajuda: 'Pelo menos $tamanhoMinimoSenha caracteres.',
              controlador: _senha,
              validar: validarSenhaNova,
              nova: true,
            ),
            const SizedBox(height: 16),
            CampoSenha(
              rotulo: 'Repita a senha nova',
              controlador: _confirmacao,
              validar: (valor) =>
                  valor == _senha.text ? null : 'As senhas não são iguais',
              nova: true,
              aoConcluir: _salvar,
            ),
            const SizedBox(height: 24),
            BotaoEnviar(
              texto: 'Salvar e entrar',
              enviando: enviando,
              erro: erro,
              aoEnviar: _salvar,
            ),
          ],
        ),
      ),
    );
  }
}
