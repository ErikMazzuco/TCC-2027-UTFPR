import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../dados/conquistas_repositorio.dart';
import '../../dados/contas_repositorio.dart';
import '../../dados/progresso_repositorio.dart';
import '../../dados/trilha_inicial.dart';
import '../../dominio/conquista.dart';
import '../../dominio/conta.dart';
import '../../dominio/desafio.dart';
import '../../dominio/jogo_memoria.dart';
import '../../dominio/mapa_corpo.dart';
import '../../dominio/modulo.dart';
import '../../dominio/progresso.dart';
import '../../dominio/quiz.dart';
import '../../dominio/semaforo_seguranca.dart';
import '../desafio/tela_jogo_memoria.dart';
import '../desafio/tela_ligue_os_pares.dart';
import '../desafio/tela_mapa_corpo.dart';
import '../desafio/tela_semaforo.dart';
import '../licao/tela_licao.dart';
import '../perfil/aba_trofeus.dart';
import '../perfil/avatar.dart';
import '../perfil/tela_editar_perfil.dart';
import '../perfil/tela_perfil.dart';
import '../quiz/tela_quiz.dart';
import '../tema.dart';
import 'aba_dashboard.dart';
import 'aba_trilha.dart';
import 'barra_navegacao.dart';
import 'detalhes_modulo.dart';
import 'painel_progresso.dart';

/// Destinos principais previstos no projeto da solução (Seção 3.2.4 do TCC).
enum AbaPrincipal { inicio, trilha, trofeus, perfil }

class TelaInicio extends StatefulWidget {
  const TelaInicio({
    super.key,
    required this.conta,
    required this.contas,
    required this.conquistas,
    required this.progresso,
    required this.aoAlterarConta,
    required this.aoSair,
    this.aoExcluirConta,
  });

  final Conta conta;
  final ContasRepositorio contas;
  final ConquistasRepositorio conquistas;
  final ProgressoRepositorio progresso;
  final ValueChanged<Conta> aoAlterarConta;
  final VoidCallback aoSair;
  final VoidCallback? aoExcluirConta;

  @override
  State<TelaInicio> createState() => _TelaInicioState();
}

class _TelaInicioState extends State<TelaInicio> {
  final _chaveAtual = GlobalKey();
  final _rolagemTrilha = ScrollController();

  AbaPrincipal _abaAtual = AbaPrincipal.inicio;

  /// Lições concluídas. Nulo enquanto o banco não responde.
  Set<String>? _concluidas;
  Map<String, ResultadoQuiz> _resultadosQuiz = const {};
  Map<Conquista, DateTime> _conquistas = const {};
  bool _falhou = false;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  @override
  void dispose() {
    _rolagemTrilha.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant TelaInicio oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.conta.id != widget.conta.id) {
      setState(() {
        _abaAtual = AbaPrincipal.inicio;
        _concluidas = null;
        _resultadosQuiz = const {};
        _conquistas = const {};
        _falhou = false;
      });
      _carregar();
    }
  }

  Future<void> _carregar() async {
    try {
      final (concluidas, quizzes, obtidas) = await (
        widget.progresso.concluidas(widget.conta.id),
        widget.progresso.resultadosQuiz(widget.conta.id),
        widget.conquistas.obtidas(widget.conta.id),
      ).wait;
      if (!mounted) return;
      setState(() {
        _concluidas = concluidas;
        _resultadosQuiz = quizzes;
        _conquistas = obtidas;
        _falhou = false;
      });
    } catch (e) {
      debugPrint('$e');
      if (mounted) setState(() => _falhou = true);
    }
  }

  ResumoProgresso? get _resumo {
    final concluidas = _concluidas;
    if (concluidas == null) return null;
    return ResumoProgresso.calcular(
      trilha: trilhaInicial,
      licoesConcluidas: concluidas,
      resultadosQuiz: _resultadosQuiz,
      conquistas: _conquistas,
    );
  }

  void _irParaAba(AbaPrincipal aba) {
    ScaffoldMessenger.of(context).clearSnackBars();
    if (_abaAtual == aba) {
      if (aba == AbaPrincipal.trilha) _rolarParaOTopo();
      return;
    }
    setState(() => _abaAtual = aba);
    if (aba == AbaPrincipal.trilha && (_concluidas?.isNotEmpty ?? false)) {
      _rolarAteAtual();
    }
  }

  void _rolarParaOTopo() {
    if (!_rolagemTrilha.hasClients) return;
    _rolagemTrilha.animateTo(
      0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _rolarAteAtual() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final alvo = _chaveAtual.currentContext;
      if (alvo == null) return;
      Scrollable.ensureVisible(
        alvo,
        alignment: 0.5,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  void _avisar(String texto, {SnackBarAction? acao}) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(texto),
          duration: Duration(seconds: acao == null ? 4 : 6),
          // Com um botão, o aviso ficaria na tela para sempre por padrão.
          persist: false,
          action: acao,
        ),
      );
  }

  Future<void> _editarPerfil() async {
    final alterada = await Navigator.of(context).push(
      MaterialPageRoute<Conta>(
        builder: (_) =>
            TelaEditarPerfil(conta: widget.conta, contas: widget.contas),
      ),
    );
    if (alterada != null && mounted) widget.aoAlterarConta(alterada);
  }

  Future<bool> _concederConquista(Conquista conquista) async {
    try {
      final nova = await widget.conquistas.conceder(widget.conta.id, conquista);
      if (nova && mounted) {
        setState(() {
          _conquistas = {..._conquistas, conquista: DateTime.now()};
        });
      }
      return nova;
    } catch (e) {
      debugPrint('$e');
      return false;
    }
  }

  void _comemorarConquistas(List<Conquista> novas) {
    if (novas.isEmpty || !mounted) return;
    final mensagem = novas.length == 1
        ? 'Troféu conquistado: ${novas.single.titulo}'
        : 'Troféus conquistados: ${novas.map((c) => c.titulo).join(', ')}';
    _avisar(
      mensagem,
      acao: SnackBarAction(
        label: 'Ver',
        onPressed: () => _irParaAba(AbaPrincipal.trofeus),
      ),
    );
  }

  /// Troféu de chegada: abrir um módulo já liberado ou concluir a primeira
  /// lição dele.
  Future<void> _darChegada(Modulo modulo) async {
    if (!trilhaInicial.liberado(modulo, _resultadosQuiz)) return;
    final conquista = Conquista.chegadaAo(modulo.numero);
    if (conquista != null && await _concederConquista(conquista)) {
      _comemorarConquistas([conquista]);
    }
  }

  static Modulo? _moduloDaLicao(Licao licao) {
    for (final modulo in trilhaInicial) {
      if (modulo.licoes.contains(licao)) return modulo;
    }
    return null;
  }

  Future<void> _abrirModulo(Modulo modulo) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => DetalhesModulo(
        modulo: modulo,
        concluidas: _concluidas ?? const {},
        resultadoQuiz: modulo.quiz == null
            ? null
            : _resultadosQuiz[modulo.quiz!.id],
        liberado: trilhaInicial.liberado(modulo, _resultadosQuiz),
        moduloAnterior: trilhaInicial.anteriorA(modulo),
      ),
    );
    if (mounted) await _darChegada(modulo);
  }

  Future<void> _abrirLicao(Licao licao) async {
    ScaffoldMessenger.of(context).clearSnackBars();
    final terminou = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        fullscreenDialog: true,
        builder: (_) => TelaLicao(licao: licao),
      ),
    );
    if (terminou != true || !mounted) return;

    try {
      await widget.progresso.concluir(widget.conta.id, licao);
      if (!mounted) return;
      setState(() => _concluidas = {...?_concluidas, licao.id});
      if (_abaAtual == AbaPrincipal.trilha) _rolarAteAtual();
      if (_moduloDaLicao(licao) case final modulo?) await _darChegada(modulo);
    } catch (e) {
      debugPrint('$e');
      if (mounted) _avisar('Não foi possível salvar a lição. Tente de novo.');
    }
  }

  Future<void> _abrirQuiz(Modulo modulo, QuizModulo quiz) async {
    ScaffoldMessenger.of(context).clearSnackBars();
    final conquistasNovas = <Conquista>[];

    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        fullscreenDialog: true,
        builder: (_) => TelaQuiz(
          modulo: modulo,
          quiz: quiz,
          aoFinalizarTentativa: (acertos) async {
            final resultado = await widget.progresso.registrarQuiz(
              widget.conta.id,
              quiz: quiz,
              acertos: acertos,
            );
            if (mounted) {
              setState(() {
                _resultadosQuiz = {..._resultadosQuiz, quiz.id: resultado};
              });
            }

            // Conta quizzes de módulos diferentes já respondidos.
            final respondidos = trilhaInicial
                .where(
                  (m) =>
                      m.quiz != null &&
                      (m.quiz!.id == quiz.id ||
                          _resultadosQuiz.containsKey(m.quiz!.id)),
                )
                .length;
            final ganhos = [
              ...Conquista.porQuizzesRespondidos(respondidos),
              if (modulo.todasLicoesConcluidas(_concluidas ?? const {}) &&
                  resultado.aprovado)
                ?Conquista.conclusaoDo(modulo.numero),
            ];
            for (final conquista in ganhos) {
              if (await _concederConquista(conquista)) {
                conquistasNovas.add(conquista);
              }
            }

            return resultado;
          },
        ),
      ),
    );

    if (!mounted) return;
    _comemorarConquistas(conquistasNovas);
  }

  Future<void> _abrirDesafio(Modulo modulo, Desafio desafio) async {
    ScaffoldMessenger.of(context).clearSnackBars();
    final conquistasNovas = <Conquista>[];

    Future<void> aoConcluir(int _) async {
      try {
        await widget.progresso.concluirDesafio(widget.conta.id, desafio);
        if (mounted) {
          setState(() => _concluidas = {...?_concluidas, desafio.id});
        }
        if (await _concederConquista(desafio.conquista)) {
          conquistasNovas.add(desafio.conquista);
        }
      } catch (e) {
        debugPrint('$e');
        if (mounted) {
          _avisar('Não foi possível salvar o desafio. Tente de novo.');
        }
      }
    }

    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        fullscreenDialog: true,
        builder: (_) => switch (desafio) {
          DesafioPares() => TelaLigueOsPares(
            modulo: modulo,
            desafio: desafio,
            aoConcluir: aoConcluir,
          ),
          DesafioMapa() => TelaMapaCorpo(
            modulo: modulo,
            desafio: desafio,
            aoConcluir: aoConcluir,
          ),
          DesafioMemoria() => TelaJogoMemoria(
            modulo: modulo,
            desafio: desafio,
            aoConcluir: aoConcluir,
          ),
          DesafioSemaforo() => TelaSemaforo(
            modulo: modulo,
            desafio: desafio,
            aoConcluir: aoConcluir,
          ),
          _ => throw UnimplementedError('Desafio sem tela: ${desafio.id}'),
        },
      ),
    );

    if (!mounted) return;
    if (_abaAtual == AbaPrincipal.trilha) _rolarAteAtual();
    _comemorarConquistas(conquistasNovas);
  }

  PreferredSizeWidget _construirAppBar() {
    return switch (_abaAtual) {
      AbaPrincipal.inicio => AppBar(
        title: const Text(
          nomeDoApp,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          // O nível fica no topo, junto do perfil, e o Início fica com o
          // foco no próximo passo.
          if (_resumo case final resumo?)
            SeloNivel(
              resumo: resumo,
              aoAbrirTrofeus: () => _irParaAba(AbaPrincipal.trofeus),
            ),
          const SizedBox(width: 4),
          IconButton(
            tooltip: 'Perfil',
            onPressed: () => _irParaAba(AbaPrincipal.perfil),
            icon: AvatarConta(
              nome: widget.conta.nome,
              foto: widget.conta.foto,
              raio: 20,
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      AbaPrincipal.trilha => AppBar(
        leading: IconButton(
          tooltip: 'Voltar ao início',
          onPressed: () => _irParaAba(AbaPrincipal.inicio),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text(
          'Trilha',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Ir para o topo',
            onPressed: _rolarParaOTopo,
            icon: const Icon(Icons.vertical_align_top),
          ),
          const SizedBox(width: 4),
        ],
      ),
      AbaPrincipal.trofeus => AppBar(
        title: const Text(
          'Troféus',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      AbaPrincipal.perfil => AppBar(
        backgroundColor: Cores.verde,
        foregroundColor: Colors.white,
        scrolledUnderElevation: 0,
        title: const Text('Perfil'),
        actions: [
          IconButton(
            tooltip: 'Editar perfil',
            onPressed: _editarPerfil,
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
    };
  }

  Widget _construirCorpo(BuildContext context) {
    if (_abaAtual == AbaPrincipal.perfil) {
      return CorpoPerfil(
        conta: widget.conta,
        contas: widget.contas,
        conquistas: widget.conquistas,
        progresso: widget.progresso,
        resumoProgresso: _resumo,
        aoAlterarConta: widget.aoAlterarConta,
        aoEditar: _editarPerfil,
        aoAbrirTrofeus: () => _irParaAba(AbaPrincipal.trofeus),
        aoSair: widget.aoSair,
        aoExcluirConta: widget.aoExcluirConta,
      );
    }

    if (_falhou) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Não foi possível carregar seu progresso.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () {
                    setState(() => _falhou = false);
                    _carregar();
                  },
                  child: const Text('Tentar de novo'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final concluidas = _concluidas;
    if (concluidas == null) {
      return const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Carregando dados'),
      );
    }

    return switch (_abaAtual) {
      AbaPrincipal.inicio => AbaDashboard(
        conta: widget.conta,
        resumo: _resumo!,
        concluidas: concluidas,
        resultadosQuiz: _resultadosQuiz,
        aoAbrirTrilha: () => _irParaAba(AbaPrincipal.trilha),
        aoAbrirModulo: _abrirModulo,
        aoAbrirLicao: _abrirLicao,
        aoAbrirQuiz: _abrirQuiz,
        aoAbrirDesafio: _abrirDesafio,
      ),
      AbaPrincipal.trilha => AbaTrilha(
        controladorRolagem: _rolagemTrilha,
        concluidas: concluidas,
        resultadosQuiz: _resultadosQuiz,
        chaveAtual: _chaveAtual,
        aoAbrirModulo: _abrirModulo,
        aoAbrirLicao: _abrirLicao,
        aoAbrirQuiz: _abrirQuiz,
        aoAbrirDesafio: _abrirDesafio,
        aoTocarBloqueada: _avisar,
      ),
      AbaPrincipal.trofeus => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 12, 24, 32 + margemDaBarra(context)),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: AbaTrofeus(obtidas: _conquistas),
          ),
        ),
      ),
      AbaPrincipal.perfil => const SizedBox.shrink(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _abaAtual == AbaPrincipal.inicio,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _irParaAba(AbaPrincipal.inicio);
      },
      child: Scaffold(
        appBar: _construirAppBar(),
        body: SafeArea(
          top: false,
          bottom: false,
          child: _construirCorpo(context),
        ),
        // O conteúdo passa por trás da barra flutuante, que é translúcida.
        extendBody: true,
        bottomNavigationBar: BarraNavegacaoFlutuante(
          selecionada: _abaAtual.index,
          aoSelecionar: (i) => _irParaAba(AbaPrincipal.values[i]),
          destinos: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Início',
            ),
            NavigationDestination(
              icon: Icon(Icons.route_outlined),
              selectedIcon: Icon(Icons.route),
              label: 'Trilha',
            ),
            NavigationDestination(
              icon: Icon(Icons.emoji_events_outlined),
              selectedIcon: Icon(Icons.emoji_events),
              label: 'Troféus',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
