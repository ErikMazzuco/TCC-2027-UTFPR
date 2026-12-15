import 'package:material_ui/material_ui.dart';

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
