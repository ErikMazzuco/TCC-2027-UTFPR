import 'package:flutter/material.dart';

import '../../app.dart';
import '../../dados/conquistas_repositorio.dart';
import '../../dados/contas_repositorio.dart';
import '../../dados/progresso_repositorio.dart';
import '../../dados/trilha_inicial.dart';
import '../../dominio/conquista.dart';
import '../../dominio/conta.dart';
import '../../dominio/modulo.dart';
import '../licao/tela_licao.dart';
import '../perfil/avatar.dart';
import '../perfil/tela_perfil.dart';
import 'caminho_licoes.dart';
import 'cartao_modulo.dart';
import 'detalhes_modulo.dart';

class TelaInicio extends StatefulWidget {
  const TelaInicio({
    super.key,
    required this.conta,
    required this.contas,
    required this.conquistas,
    required this.progresso,
    required this.aoAlterarConta,
    required this.aoSair,
  });

  final Conta conta;
  final ContasRepositorio contas;
  final ConquistasRepositorio conquistas;
  final ProgressoRepositorio progresso;
  final ValueChanged<Conta> aoAlterarConta;
  final VoidCallback aoSair;

  @override
  State<TelaInicio> createState() => _TelaInicioState();
}

class _TelaInicioState extends State<TelaInicio> {
  final _chaveAtual = GlobalKey();

  /// Lições concluídas. Nulo enquanto o banco não responde.
  Set<String>? _concluidas;
  bool _falhou = false;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final concluidas = await widget.progresso.concluidas(widget.conta.id);
      if (!mounted) return;
      setState(() => _concluidas = concluidas);
      if (concluidas.isNotEmpty) _rolarAteAtual();
    } catch (e) {
      debugPrint('$e');
      if (mounted) setState(() => _falhou = true);
    }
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

  void _abrirPerfil({AbaPerfil aba = AbaPerfil.sobre}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TelaPerfil(
          conta: widget.conta,
          contas: widget.contas,
          conquistas: widget.conquistas,
          abaInicial: aba,
          aoAlterarConta: widget.aoAlterarConta,
          aoSair: widget.aoSair,
        ),
      ),
    );
  }

  Future<void> _darPontoDePartida() async {
    const trofeu = Conquista.pontoDePartida;
    final novo = await widget.conquistas.conceder(widget.conta.id, trofeu);
    if (!novo || !mounted) return;
    _avisar(
      'Troféu conquistado: ${trofeu.titulo}',
      acao: SnackBarAction(
        label: 'Ver',
        onPressed: () => _abrirPerfil(aba: AbaPerfil.trofeus),
      ),
    );
  }

  Future<void> _abrirModulo(Modulo modulo) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => DetalhesModulo(modulo: modulo),
    );
    if (mounted) await _darPontoDePartida();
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
      _rolarAteAtual();
      await _darPontoDePartida();
    } catch (e) {
      debugPrint('$e');
      if (mounted) _avisar('Não foi possível salvar a lição. Tente de novo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          nomeDoApp,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Perfil',
            onPressed: _abrirPerfil,
            icon: AvatarConta(
              nome: widget.conta.nome,
              foto: widget.conta.foto,
              raio: 20,
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Olá, ${widget.conta.primeiroNome}!',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 16),
                  ..._trilha(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _trilha() {
    final concluidas = _concluidas;
    if (_falhou) {
      return [
        const Text('Não foi possível carregar seu progresso.'),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: () {
            setState(() => _falhou = false);
            _carregar();
          },
          child: const Text('Tentar de novo'),
        ),
      ];
    }
    if (concluidas == null) return const [];

    return [
      for (final modulo in trilhaInicial) ...[
        CartaoModulo(
          modulo: modulo,
          concluidas: concluidas,
          aoTocar: modulo.disponivel ? () => _abrirModulo(modulo) : null,
        ),
        if (modulo.licoes.isNotEmpty)
          CaminhoLicoes(
            modulo: modulo,
            concluidas: concluidas,
            chaveAtual: _chaveAtual,
            aoAbrir: _abrirLicao,
            aoTocarBloqueada: _avisar,
          ),
      ],
    ];
  }
}
