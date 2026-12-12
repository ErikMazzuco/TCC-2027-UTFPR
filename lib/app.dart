import 'package:flutter/material.dart';

import 'dados/conquistas_repositorio.dart';
import 'dados/contas_repositorio.dart';
import 'dados/progresso_repositorio.dart';
import 'dominio/conta.dart';
import 'interface/acesso/tela_login.dart';
import 'interface/inicio/tela_inicio.dart';
import 'interface/tema.dart';

/// Nome provisório do aplicativo. Trocar aqui muda em todas as telas.
const nomeDoApp = 'FitTrilha';

class App extends StatefulWidget {
  const App({
    super.key,
    required this.contas,
    required this.conquistas,
    required this.progresso,
  });

  final ContasRepositorio contas;
  final ConquistasRepositorio conquistas;
  final ProgressoRepositorio progresso;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late Future<void> _abertura = _abrir();
  Conta? _conta;

  /// Preenche o login depois de sair, para a pessoa só digitar a senha.
  String? _ultimoEmail;

  Future<void> _abrir() async {
    _conta = await widget.contas.contaAtual();
  }

  Future<void> _sair() async {
    await widget.contas.sair();
    if (!mounted) return;
    setState(() {
      _ultimoEmail = _conta?.email;
      _conta = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: nomeDoApp,
      debugShowCheckedModeBanner: false,
      theme: criarTema(),
      home: FutureBuilder<void>(
        future: _abertura,
        builder: (context, abertura) {
          if (abertura.connectionState != ConnectionState.done) {
            return const Scaffold(backgroundColor: Cores.verde);
          }
          if (abertura.hasError) {
            return _FalhaAoAbrir(
              aoTentar: () => setState(() => _abertura = _abrir()),
            );
          }
          final conta = _conta;
          if (conta == null) {
            return TelaLogin(
              contas: widget.contas,
              emailInicial: _ultimoEmail,
              aoEntrar: (conta) => setState(() => _conta = conta),
            );
          }
          return TelaInicio(
            conta: conta,
            contas: widget.contas,
            conquistas: widget.conquistas,
            progresso: widget.progresso,
            aoAlterarConta: (conta) => setState(() => _conta = conta),
            aoSair: _sair,
          );
        },
      ),
    );
  }
}

class _FalhaAoAbrir extends StatelessWidget {
  const _FalhaAoAbrir({required this.aoTentar});

  final VoidCallback aoTentar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Não foi possível abrir os dados salvos neste aparelho.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: aoTentar,
                  child: const Text('Tentar de novo'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
