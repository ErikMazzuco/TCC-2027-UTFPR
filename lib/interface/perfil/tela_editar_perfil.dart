import 'dart:typed_data';

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:material_ui/material_ui.dart';

import '../../dados/contas_repositorio.dart';
import '../../dominio/conta.dart';
import '../../dominio/rede_social.dart';
import '../formulario.dart';
import '../tema.dart';
import 'avatar.dart';
import 'foto.dart';
import 'icone_rede.dart';

/// Ao salvar, fecha devolvendo a [Conta] atualizada.
class TelaEditarPerfil extends StatefulWidget {
  const TelaEditarPerfil({
    super.key,
    required this.conta,
    required this.contas,
    this.escolherFoto = escolherFotoDoAparelho,
  });

  final Conta conta;
  final ContasRepositorio contas;
  final Future<Uint8List?> Function() escolherFoto;

  @override
  State<TelaEditarPerfil> createState() => _TelaEditarPerfilState();
}

class _TelaEditarPerfilState extends State<TelaEditarPerfil>
    with EnvioDeFormulario {
  late final _nome = TextEditingController(text: widget.conta.nome);
  late final _email = TextEditingController(text: widget.conta.email);
  late final _links = {
    for (final rede in RedeSocial.values)
      rede: TextEditingController(text: widget.conta.redes[rede]),
  };
  late Uint8List? _foto = widget.conta.foto;

  @override
  void dispose() {
    _nome.dispose();
    _email.dispose();
    for (final controlador in _links.values) {
      controlador.dispose();
    }
    super.dispose();
  }

  bool get _alterado {
    final textos = {
      for (final MapEntry(key: rede, value: controlador) in _links.entries)
        if (controlador.text.trim().isNotEmpty)
          rede: rede.normalizar(controlador.text) ?? controlador.text.trim(),
    };
    return _nome.text.trim() != widget.conta.nome ||
        normalizarEmail(_email.text) != widget.conta.email ||
        !identical(_foto, widget.conta.foto) ||
        !mapEquals(textos, widget.conta.redes);
  }

  Future<void> _trocarFoto() async {
    try {
      final escolhida = await widget.escolherFoto();
      if (escolhida == null) return;
      final pronta = await prepararFoto(escolhida);
      if (mounted) setState(() => _foto = pronta);
    } catch (e) {
      debugPrint('$e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não deu para usar essa foto. Tente uma JPG ou PNG.'),
        ),
      );
    }
  }

  void _salvar() {
    enviar(() async {
      final conta = await widget.contas.atualizarPerfil(
        widget.conta.id,
        nome: _nome.text,
        email: _email.text,
        foto: _foto,
        redes: {
          for (final MapEntry(key: rede, value: controlador) in _links.entries)
            rede: ?rede.normalizar(controlador.text),
        },
      );
      if (mounted) Navigator.of(context).pop(conta);
    });
  }

  Future<void> _confirmarSaida() async {
    final descartar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Descartar alterações?'),
        content: const Text('O que você mudou no perfil não foi salvo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continuar editando'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );
    if (descartar == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return PopScope(
      canPop: !enviando && !_alterado,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu && !enviando) _confirmarSaida();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Editar perfil')),
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Form(
                  key: formulario,
                  autovalidateMode: modoValidacao,
                  onChanged: () => setState(() {}),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: AvatarConta(
                          nome: _nome.text,
                          foto: _foto,
                          raio: 52,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          TextButton(
                            onPressed: enviando ? null : _trocarFoto,
                            child: Text(
                              _foto == null ? 'Escolher foto' : 'Trocar foto',
                            ),
                          ),
                          if (_foto != null)
                            TextButton(
                              onPressed: enviando
                                  ? null
                                  : () => setState(() => _foto = null),
                              child: const Text('Remover foto'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nome,
                        decoration: const InputDecoration(
                          labelText: 'Nome',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        validator: validarNome,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _email,
                        decoration: const InputDecoration(
                          labelText: 'E-mail',
                          helperText: 'É com ele que você entra no app.',
                          prefixIcon: Icon(Icons.mail_outline),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        validator: validarEmail,
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Redes sociais',
                        style: textos.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Cole o link do seu perfil. Deixe em branco o que não '
                        'usar.',
                        style: textos.bodyMedium?.copyWith(
                          color: context.cores.tintaSuave,
                        ),
                      ),
                      for (final MapEntry(key: rede, value: controlador)
                          in _links.entries) ...[
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: controlador,
                          decoration: InputDecoration(
                            labelText: rede.nome,
                            hintText: rede.exemplo,
                            errorMaxLines: 2,
                            prefixIcon: IconeRede(rede),
                          ),
                          keyboardType: TextInputType.url,
                          textInputAction: rede == RedeSocial.values.last
                              ? TextInputAction.done
                              : TextInputAction.next,
                          autocorrect: false,
                          validator: rede.validar,
                        ),
                      ],
                      const SizedBox(height: 28),
                      BotaoEnviar(
                        texto: 'Salvar',
                        enviando: enviando,
                        erro: erro,
                        aoEnviar: _salvar,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
