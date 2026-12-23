import 'dart:async';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../dominio/conta.dart';
import '../formulario.dart';
import '../tema.dart';

/// Campo para o código que chega por e-mail, com o pedido de outro código.
/// Usado ao confirmar o cadastro e ao criar uma senha nova (#47).
class FormularioCodigo extends StatefulWidget {
  const FormularioCodigo({
    super.key,
    required this.aoConfirmar,
    required this.aoReenviar,
    this.codigoEnviado = true,
    this.espera = const Duration(seconds: 60),
  });

  final Future<void> Function(String codigo) aoConfirmar;
  final Future<void> Function() aoReenviar;

  /// Falso quando a pessoa chega sem um código recém-enviado: aí já pode
  /// pedir outro, sem esperar.
  final bool codigoEnviado;

  /// Intervalo mínimo entre dois envios, o mesmo do Supabase.
  final Duration espera;

  @override
  State<FormularioCodigo> createState() => _FormularioCodigoState();
}

class _FormularioCodigoState extends State<FormularioCodigo>
    with EnvioDeFormulario {
  /// No navegador do iPhone, o teclado só abre com um toque da pessoa: focar
  /// sozinho deixaria o campo marcado e sem teclado.
  static final _focarAoAbrir =
      !(kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);

  final _codigo = TextEditingController();
  Timer? _relogio;
  int _faltam = 0;
  bool _reenviando = false;
  bool _reenviado = false;

  @override
  void initState() {
    super.initState();
    if (widget.codigoEnviado) _esperar();
  }

  @override
  void dispose() {
    _relogio?.cancel();
    _codigo.dispose();
    super.dispose();
  }

  void _esperar() {
    _relogio?.cancel();
    _faltam = widget.espera.inSeconds;
    if (_faltam == 0) return;
    // Pelo horário, e não contando batidas: o relógio para enquanto a pessoa
    // está no app de e-mail.
    final fim = DateTime.now().add(widget.espera);
    _relogio = Timer.periodic(const Duration(seconds: 1), (relogio) {
      final resta = fim.difference(DateTime.now());
      setState(() => _faltam = resta.isNegative ? 0 : resta.inSeconds + 1);
      if (_faltam == 0) relogio.cancel();
    });
  }

  void _confirmar() => enviar(() => widget.aoConfirmar(_codigo.text));

  Future<void> _reenviar() async {
    setState(() {
      _reenviando = true;
      _reenviado = false;
      erro = null;
    });
    try {
      await widget.aoReenviar();
      if (!mounted) return;
      _codigo.clear();
      setState(() {
        _reenviado = true;
        _esperar();
      });
    } on ErroConta catch (e) {
      if (mounted) setState(() => erro = e.mensagem);
    } catch (e, pilha) {
      debugPrint('$e\n$pilha');
      if (mounted) setState(() => erro = 'Algo deu errado. Tente de novo.');
    } finally {
      if (mounted) setState(() => _reenviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Form(
      key: formulario,
      autovalidateMode: modoValidacao,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _codigo,
            autofocus: _focarAoAbrir,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(tamanhoMaximoCodigo),
            ],
            style: textos.titleLarge?.copyWith(letterSpacing: 6),
            decoration: const InputDecoration(
              labelText: 'Código',
              helperText: 'Não chegou? Olhe também no spam.',
              prefixIcon: Icon(Icons.pin_outlined),
            ),
            validator: validarCodigo,
            onFieldSubmitted: (_) => _confirmar(),
          ),
          const SizedBox(height: 24),
          if (_reenviado) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                'Enviamos outro código. Use só o mais novo.',
                textAlign: TextAlign.center,
                style: textos.bodyMedium?.copyWith(
                  color: context.cores.destaque,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          BotaoEnviar(
            texto: 'Confirmar',
            enviando: enviando,
            erro: erro,
            aoEnviar: _confirmar,
          ),
          const SizedBox(height: 12),
          TextButton(
            // A contagem é informação: precisa ser lida mesmo com o botão
            // desligado.
            style: TextButton.styleFrom(
              disabledForegroundColor: context.cores.tintaSuave,
            ),
            onPressed: enviando || _reenviando || _faltam > 0
                ? null
                : _reenviar,
            child: Text(
              _faltam > 0
                  ? 'Enviar outro código em $_faltam s'
                  : 'Enviar outro código',
            ),
          ),
        ],
      ),
    );
  }
}
