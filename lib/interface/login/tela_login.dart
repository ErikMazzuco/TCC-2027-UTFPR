import 'package:flutter/material.dart';

import '../../app.dart';
import '../inicio/tela_inicio.dart';
import '../tema.dart';

/// Entrada local: só identifica quem está usando o aparelho.
///
/// O TCC deixa autenticação em servidor fora do escopo (Seção 3.1.2), por isso
/// não há senha nem conta.
class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  final _formulario = GlobalKey<FormState>();
  final _nome = TextEditingController();

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  void _entrar() {
    if (!_formulario.currentState!.validate()) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => TelaInicio(nomeUsuario: _nome.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Form(
                key: _formulario,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor: Cores.verde,
                        child: Icon(
                          Icons.fitness_center,
                          size: 34,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      nomeDoApp,
                      style: textos.headlineLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Aprenda os conceitos por trás do treino, '
                      'um módulo de cada vez.',
                      style: textos.bodyLarge?.copyWith(
                        color: Cores.tintaSuave,
                      ),
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _nome,
                      decoration: const InputDecoration(
                        labelText: 'Seu nome',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _entrar(),
                      validator: (valor) =>
                          (valor == null || valor.trim().isEmpty)
                          ? 'Digite seu nome para entrar'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _entrar,
                      child: const Text('Entrar'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
