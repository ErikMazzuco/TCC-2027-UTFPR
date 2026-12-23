import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'dados/conquistas_repositorio.dart';
import 'dados/contas_repositorio.dart';
import 'dados/progresso_repositorio.dart';
import 'dados/sincronizacao_repositorio.dart';
import 'dominio/conta.dart';
import 'dominio/preferencia_tema.dart';
import 'dominio/privacidade.dart';
import 'interface/acesso/tela_login.dart';
import 'interface/controle_tema.dart';
import 'interface/inicio/tela_inicio.dart';
import 'interface/onboarding/tela_onboarding.dart';
import 'interface/privacidade/tela_consentimento.dart';
import 'interface/sincronizacao.dart';
import 'interface/splash/tela_splash.dart';
import 'interface/tema.dart';

/// Nome do aplicativo. Trocar aqui muda em todas as telas.
const nomeDoApp = 'FitTrilha';

class App extends StatefulWidget {
  const App({
    super.key,
    required this.contas,
    required this.conquistas,
    required this.progresso,
    this.sincronizacao,
    this.duracaoMinimaSplash = Duration.zero,
  });

  final ContasRepositorio contas;
  final ConquistasRepositorio conquistas;
  final ProgressoRepositorio progresso;

  /// Conta online (#45). Nula nos testes que não tratam da nuvem.
  final SincronizacaoRepositorio? sincronizacao;

  /// Tempo mínimo de exibição da Splash Screen para transição suave após a
  /// Launch Screen nativa.
  final Duration duracaoMinimaSplash;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late Future<void> _abertura = _abrir();
  Conta? _conta;
  bool _onboardingConcluido = false;

  /// Tema escolhido no Perfil (#56), lido do banco ao abrir.
  PreferenciaTema _tema = PreferenciaTema.automatico;

  /// Preenche o login depois de sair, para a pessoa só digitar a senha.
  String? _ultimoEmail;

  /// A volta da página do Google que não deu certo, para o login explicar.
  String? _erroAoVoltar;

  /// Muda quando chegam dados da nuvem, para o Início recarregar.
  int _versaoDosDados = 0;

  late final AppLifecycleListener _ciclo = AppLifecycleListener(
    onResume: _sincronizar,
  );

  @override
  void initState() {
    super.initState();
    _ciclo;
    widget.sincronizacao?.dadosRecebidos.addListener(_aoReceberDaNuvem);
  }

  @override
  void dispose() {
    widget.sincronizacao?.dadosRecebidos.removeListener(_aoReceberDaNuvem);
    _ciclo.dispose();
    super.dispose();
  }

  void _sincronizar() {
    if (_conta != null) unawaited(widget.sincronizacao?.sincronizar());
  }

  Future<void> _aoReceberDaNuvem() async {
    final conta = await widget.contas.contaAtual();
    if (!mounted || conta == null || conta.id != _conta?.id) return;
    setState(() {
      _conta = conta;
      _versaoDosDados++;
    });
  }

  Future<void> _abrir() async {
    final atraso = widget.duracaoMinimaSplash > Duration.zero
        ? Future<void>.delayed(widget.duracaoMinimaSplash)
        : Future<void>.value();
    final (conta, onboarding, tema, _) = await (
      widget.contas.contaAtual(),
      widget.contas.onboardingConcluido(),
      widget.contas.preferenciaTema(),
      atraso,
    ).wait;
    if (mounted) setState(() => _tema = tema);
    // Quem acabou de voltar do Google é quem vai usar o app.
    _conta = await _voltarDoGoogle() ?? conta;
    _onboardingConcluido = onboarding || _conta != null;
    _sincronizar();
  }

  /// No navegador, voltar da página do Google abre o app de novo (#61): a
  /// entrada termina aqui, ainda na tela de abertura.
  Future<Conta?> _voltarDoGoogle() async {
    try {
      return await widget.contas.concluirGoogle();
    } on ErroConta catch (erro) {
      _erroAoVoltar = erro.mensagem;
      return null;
    }
  }

  Future<void> _concluirOnboarding() async {
    try {
      await widget.contas.concluirOnboarding();
    } catch (e) {
      debugPrint('$e');
    }
    if (!mounted) return;
    setState(() => _onboardingConcluido = true);
  }

  Future<void> _escolherTema(PreferenciaTema tema) async {
    setState(() => _tema = tema);
    try {
      await widget.contas.salvarPreferenciaTema(tema);
    } catch (e) {
      // O tema já trocou na tela; só não fica salvo para a próxima abertura.
      debugPrint('$e');
    }
  }

  Future<void> _sair() async {
    await widget.contas.sair();
    if (!mounted) return;
    setState(() {
      _ultimoEmail = _conta?.email;
      _erroAoVoltar = null;
      _conta = null;
    });
  }

  void _aoExcluirConta() {
    if (!mounted) return;
    setState(() {
      _ultimoEmail = null;
      _erroAoVoltar = null;
      _conta = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp(
      title: nomeDoApp,
      debugShowCheckedModeBanner: false,
      theme: criarTema(),
      darkTheme: criarTema(brilho: Brightness.dark),
      themeMode: modoDoTema(_tema),
      home: FutureBuilder<void>(
        future: _abertura,
        builder: (context, abertura) {
          if (abertura.connectionState != ConnectionState.done) {
            return const TelaSplash();
          }
          if (abertura.hasError) {
            return _FalhaAoAbrir(
              aoTentar: () => setState(() => _abertura = _abrir()),
            );
          }
          final conta = _conta;
          if (conta != null && conta.consentimentoPendente) {
            return TelaConsentimento(
              conta: conta,
              contas: widget.contas,
              aoConsentir: (conta) => setState(() => _conta = conta),
              aoSair: _sair,
              aoExcluirConta: _aoExcluirConta,
            );
          }
          if (conta != null) {
            return TelaInicio(
              key: ValueKey(_versaoDosDados),
              conta: conta,
              contas: widget.contas,
              conquistas: widget.conquistas,
              progresso: widget.progresso,
              aoAlterarConta: (conta) => setState(() => _conta = conta),
              aoSair: _sair,
              aoExcluirConta: _aoExcluirConta,
            );
          }
          if (!_onboardingConcluido) {
            return TelaOnboarding(
              aoConcluir: _concluirOnboarding,
              contaOnline: widget.contas.nuvemAtiva,
            );
          }
          return TelaLogin(
            contas: widget.contas,
            emailInicial: _ultimoEmail,
            erroInicial: _erroAoVoltar,
            aoEntrar: (conta) {
              setState(() {
                _conta = conta;
                _onboardingConcluido = true;
              });
              _sincronizar();
            },
          );
        },
      ),
    );
    final sincronizacao = widget.sincronizacao;
    final comTema = ControleDeTema(
      atual: _tema,
      aoEscolher: _escolherTema,
      child: app,
    );
    return sincronizacao == null
        ? comTema
        : EscopoSincronizacao(sincronizacao: sincronizacao, child: comTema);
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
