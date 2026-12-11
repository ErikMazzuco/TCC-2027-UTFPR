import 'package:flutter/material.dart';

import '../../dominio/conta.dart';
import '../tema.dart';

class CampoSenha extends StatefulWidget {
  const CampoSenha({
    super.key,
    required this.rotulo,
    required this.controlador,
    required this.validar,
    this.ajuda,
    this.nova = false,
    this.aoConcluir,
  });

  final String rotulo;
  final TextEditingController controlador;
  final FormFieldValidator<String> validar;
  final String? ajuda;

  /// Verdadeiro ao criar conta: o gerenciador de senhas pode sugerir uma.
  final bool nova;

  /// Quando existe, este é o último campo do formulário.
  final VoidCallback? aoConcluir;

  @override
  State<CampoSenha> createState() => _CampoSenhaState();
}

class _CampoSenhaState extends State<CampoSenha> {
  bool _visivel = false;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controlador,
      obscureText: !_visivel,
      enableSuggestions: false,
      autocorrect: false,
      autofillHints: [
        widget.nova ? AutofillHints.newPassword : AutofillHints.password,
      ],
      textInputAction: widget.aoConcluir == null
          ? TextInputAction.next
          : TextInputAction.done,
      onFieldSubmitted: (_) => widget.aoConcluir?.call(),
      validator: widget.validar,
      decoration: InputDecoration(
        labelText: widget.rotulo,
        helperText: widget.ajuda,
        helperMaxLines: 3,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: _visivel ? 'Esconder senha' : 'Mostrar senha',
          onPressed: () => setState(() => _visivel = !_visivel),
          icon: Icon(
            _visivel
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
          ),
        ),
      ),
    );
  }
}

/// Botão principal com a mensagem de erro logo acima dele.
class BotaoEnviar extends StatelessWidget {
  const BotaoEnviar({
    super.key,
    required this.texto,
    required this.enviando,
    required this.aoEnviar,
    this.erro,
  });

  final String texto;
  final bool enviando;
  final VoidCallback aoEnviar;
  final String? erro;

  @override
  Widget build(BuildContext context) {
    final cores = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (erro case final mensagem?) ...[
          Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cores.errorContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                mensagem,
                style: TextStyle(color: cores.onErrorContainer),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        FilledButton(
          onPressed: enviando ? null : aoEnviar,
          child: enviando
              ? const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Cores.verde,
                    semanticsLabel: 'Aguarde',
                  ),
                )
              : Text(texto),
        ),
      ],
    );
  }
}

/// Guarda o estado de envio comum às telas de login e de criar conta.
mixin EnvioDeFormulario<T extends StatefulWidget> on State<T> {
  final formulario = GlobalKey<FormState>();
  bool enviando = false;
  String? erro;

  Future<void> enviar(Future<void> Function() acao) async {
    if (enviando || !formulario.currentState!.validate()) return;
    setState(() {
      enviando = true;
      erro = null;
    });
    try {
      await acao();
    } on ErroConta catch (e) {
      if (mounted) setState(() => erro = e.mensagem);
    } catch (e, pilha) {
      debugPrint('$e\n$pilha');
      if (mounted) setState(() => erro = 'Algo deu errado. Tente de novo.');
    } finally {
      if (mounted) setState(() => enviando = false);
    }
  }
}
