import 'package:flutter/material.dart';

import '../../dados/contas_repositorio.dart';
import '../../dominio/conta.dart';
import '../formulario.dart';
import 'campo_senha.dart';
import 'estrutura_acesso.dart';

/// Ao terminar, fecha devolvendo a [Conta] criada.
class TelaCriarConta extends StatefulWidget {
  const TelaCriarConta({super.key, required this.contas});

  final ContasRepositorio contas;

  @override
  State<TelaCriarConta> createState() => _TelaCriarContaState();
}

class _TelaCriarContaState extends State<TelaCriarConta>
    with EnvioDeFormulario {
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmacao = TextEditingController();

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    _senha.dispose();
    _confirmacao.dispose();
    super.dispose();
  }

  void _criar() {
    enviar(() async {
      final conta = await widget.contas.criar(
        nome: _nome.text,
        email: _email.text,
        senha: _senha.text,
      );
      if (mounted) Navigator.of(context).pop(conta);
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Evita sair no meio da gravação e ficar sem saber se a conta existe.
      canPop: !enviando,
      child: EstruturaAcesso(
        titulo: 'Criar conta',
        descricao: 'Sua conta fica salva só neste aparelho.',
        mostrarVoltar: true,
        formulario: Form(
          key: formulario,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nome,
                  decoration: const InputDecoration(
                    labelText: 'Nome',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  validator: validarNome,
                ),
                const SizedBox(height: 16),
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
                  ajuda:
                      'Pelo menos $tamanhoMinimoSenha caracteres. '
                      'Anote: não dá para recuperar.',
                  controlador: _senha,
                  validar: validarSenhaNova,
                  nova: true,
                ),
                const SizedBox(height: 16),
                CampoSenha(
                  rotulo: 'Repita a senha',
                  controlador: _confirmacao,
                  validar: (valor) =>
                      valor == _senha.text ? null : 'As senhas não são iguais',
                  nova: true,
                  aoConcluir: _criar,
                ),
                const SizedBox(height: 24),
                BotaoEnviar(
                  texto: 'Criar conta',
                  enviando: enviando,
                  erro: erro,
                  aoEnviar: _criar,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
