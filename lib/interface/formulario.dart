import 'package:material_ui/material_ui.dart';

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

  /// Nulo deixa o botão desligado.
  final VoidCallback? aoEnviar;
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
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 20,
                    color: cores.onErrorContainer,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      mensagem,
                      style: TextStyle(color: cores.onErrorContainer),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        FilledButton(
          onPressed: enviando ? null : aoEnviar,
          child: enviando
              ? SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: context.cores.destaque,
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
///
/// Ativa validação reativa após a primeira tentativa com erro para que a pessoa
/// veja o aviso desaparecer assim que corrigir o campo (Heurística #9 de
/// Nielsen).
mixin EnvioDeFormulario<T extends StatefulWidget> on State<T> {
  final formulario = GlobalKey<FormState>();
  bool enviando = false;
  bool jaTentouEnviar = false;
  String? erro;

  AutovalidateMode get modoValidacao => jaTentouEnviar
      ? AutovalidateMode.onUserInteraction
      : AutovalidateMode.disabled;

  /// Confere os campos e, se estiverem certos, faz a [acao].
  Future<void> enviar(Future<void> Function() acao) async {
    if (enviando) return;
    if (!formulario.currentState!.validate()) {
      if (!jaTentouEnviar) setState(() => jaTentouEnviar = true);
      return;
    }
    await executar(acao);
  }

  /// Faz uma [acao] que não depende dos campos, mostrando o erro se houver.
  Future<void> executar(Future<void> Function() acao) async {
    if (enviando) return;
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
