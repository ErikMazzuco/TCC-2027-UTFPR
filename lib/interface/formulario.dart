import 'package:flutter/material.dart';

import '../dominio/conta.dart';
import 'tema.dart';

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

/// Estado de envio comum às telas com formulário.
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
