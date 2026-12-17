import 'package:material_ui/material_ui.dart';

import '../../dominio/modulo.dart';
import '../../dominio/quiz.dart';
import '../tema.dart';

/// Quiz de verificação de compreensão do módulo com feedback explicativo curto
/// imediato a cada resposta (Roediger e Karpicke, 2006; Hattie e Timperley,
/// 2007).
class TelaQuiz extends StatefulWidget {
  const TelaQuiz({
    super.key,
    required this.modulo,
    required this.quiz,
    required this.aoFinalizarTentativa,
  });

  final Modulo modulo;
  final QuizModulo quiz;

  /// Persiste a tentativa assim que a última pergunta é concluída.
  final Future<ResultadoQuiz> Function(int acertos) aoFinalizarTentativa;

  @override
  State<TelaQuiz> createState() => _TelaQuizState();
}

class _TelaQuizState extends State<TelaQuiz> {
  static const _letras = ['A', 'B', 'C', 'D', 'E'];

  int _indice = 0;
  int? _selecionada;
  bool _confirmada = false;
  int _acertos = 0;
  final Set<String> _licoesParaRevisar = {};

  bool _salvando = false;
  String? _erroSalvar;
  ResultadoQuiz? _resultadoSalvo;

  bool get _concluiu => _resultadoSalvo != null;
  bool get _emAndamento => !_concluiu && (_indice > 0 || _confirmada);

  void _confirmarResposta() {
    final escolhida = _selecionada;
    if (escolhida == null || _confirmada) return;
    final pergunta = widget.quiz.perguntas[_indice];
    setState(() {
      _confirmada = true;
      if (pergunta.acertou(escolhida)) {
        _acertos++;
      } else {
        _licoesParaRevisar.add(pergunta.licaoRelacionadaId);
      }
    });
  }

  Future<void> _avancar() async {
    final ultima = _indice == widget.quiz.perguntas.length - 1;
    if (!ultima) {
      setState(() {
        _indice++;
        _selecionada = null;
        _confirmada = false;
      });
      return;
    }
    await _salvarResultado();
  }

  Future<void> _salvarResultado() async {
    if (_salvando) return;
    setState(() {
      _salvando = true;
      _erroSalvar = null;
    });
    try {
      final salvo = await widget.aoFinalizarTentativa(_acertos);
      if (!mounted) return;
      setState(() {
        _resultadoSalvo = salvo;
        _salvando = false;
      });
    } catch (e) {
      debugPrint('$e');
      if (!mounted) return;
      setState(() {
        _salvando = false;
        _erroSalvar = 'Não foi possível salvar seu resultado. Tente de novo.';
      });
    }
  }

  void _refazer() {
    setState(() {
      _indice = 0;
      _selecionada = null;
      _confirmada = false;
      _acertos = 0;
      _licoesParaRevisar.clear();
      _erroSalvar = null;
      _resultadoSalvo = null;
    });
  }

  Future<void> _confirmarFechamento() async {
    if (!_emAndamento) {
      Navigator.of(context).pop(_concluiu);
      return;
    }
    final sair = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair do quiz?'),
        content: const Text(
          'Seu progresso nesta tentativa ainda não foi salvo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continuar respondendo'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (sair == true && mounted) Navigator.of(context).pop(false);
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final total = widget.quiz.totalPerguntas;
    final progresso = _concluiu ? 1.0 : (_indice + 1) / total;

    return PopScope(
      canPop: !_emAndamento && !_salvando,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu && !_salvando) _confirmarFechamento();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Fechar quiz',
            onPressed: _salvando ? null : _confirmarFechamento,
            icon: const Icon(Icons.close),
          ),
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Row(
              children: [
                Expanded(
                  child: TweenAnimationBuilder(
                    tween: Tween(end: progresso),
                    duration: const Duration(milliseconds: 300),
                    builder: (_, valor, _) => LinearProgressIndicator(
                      value: valor,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(5),
                      backgroundColor: context.cores.bloqueado,
                      semanticsLabel: _concluiu
                          ? 'Quiz concluído'
                          : 'Pergunta ${_indice + 1} de $total',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  _concluiu ? '$total/$total' : '${_indice + 1}/$total',
                  style: textos.labelLarge?.copyWith(
                    color: context.cores.tintaSuave,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: _concluiu
                  ? _ResumoResultado(
                      modulo: widget.modulo,
                      quiz: widget.quiz,
                      acertosTentativa: _acertos,
                      resultado: _resultadoSalvo!,
                      licoesParaRevisar: _licoesParaRevisar,
                      aoRefazer: _refazer,
                      aoConcluir: () => Navigator.of(context).pop(true),
                    )
                  : _corpoPergunta(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _corpoPergunta(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final pergunta = widget.quiz.perguntas[_indice];
    final ultima = _indice == widget.quiz.perguntas.length - 1;
    final acertou =
        _confirmada && _selecionada != null && pergunta.acertou(_selecionada!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            key: ValueKey(_indice),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.quiz_outlined, color: context.cores.destaque),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.quiz.titulo,
                        style: textos.titleSmall?.copyWith(
                          color: context.cores.destaque,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  pergunta.enunciado,
                  style: textos.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 20),
                for (final (i, alternativa)
                    in pergunta.alternativas.indexed) ...[
                  _CartaoAlternativa(
                    letra: i < _letras.length ? _letras[i] : '${i + 1}',
                    texto: alternativa.texto,
                    selecionada: _selecionada == i,
                    confirmada: _confirmada,
                    ehCorreta: i == pergunta.indiceCorreta,
                    aoTocar: _confirmada
                        ? null
                        : () => setState(() => _selecionada = i),
                  ),
                  const SizedBox(height: 10),
                ],
                if (_confirmada && _selecionada != null) ...[
                  const SizedBox(height: 8),
                  Semantics(
                    liveRegion: true,
                    child: _CartaoFeedback(
                      acertou: acertou,
                      explicacao: pergunta.feedbackPara(_selecionada!),
                      fonte: pergunta.fonte,
                    ),
                  ),
                ],
                if (_erroSalvar case final erro?) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      erro,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: FilledButton(
            onPressed: _salvando
                ? null
                : (_confirmada
                      ? _avancar
                      : (_selecionada == null ? null : _confirmarResposta)),
            child: _salvando
                ? SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: context.cores.destaque,
                      semanticsLabel: 'Salvando resultado',
                    ),
                  )
                : Text(
                    !_confirmada
                        ? 'Confirmar resposta'
                        : (ultima ? 'Ver resultado' : 'Próxima pergunta'),
                  ),
          ),
        ),
      ],
    );
  }
}

class _CartaoAlternativa extends StatelessWidget {
  const _CartaoAlternativa({
    required this.letra,
    required this.texto,
    required this.selecionada,
    required this.confirmada,
    required this.ehCorreta,
    required this.aoTocar,
  });

  final String letra;
  final String texto;
  final bool selecionada;
  final bool confirmada;
  final bool ehCorreta;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    Color fundo = context.cores.cartao;
    Color borda = context.cores.bordaSuave;
    Color corBadge = context.cores.fundo;
    Color corLetra = context.cores.tinta;
    IconData? iconeFinal;
    Color? corIcone;

    if (confirmada) {
      if (ehCorreta) {
        fundo = context.cores.verdeSuave;
        borda = context.cores.destaque;
        corBadge = Cores.verde;
        corLetra = Colors.white;
        iconeFinal = Icons.check_circle;
        corIcone = context.cores.destaque;
      } else if (selecionada) {
        fundo = context.cores.revisaoFundo;
        borda = context.cores.revisaoTinta;
        corBadge = context.cores.revisaoTinta;
        corLetra = context.cores.cartao;
        iconeFinal = Icons.info;
        corIcone = context.cores.revisaoTinta;
      }
    } else if (selecionada) {
      fundo = context.cores.verdeSuave;
      borda = context.cores.destaque;
      corBadge = Cores.verde;
      corLetra = Colors.white;
    }

    return Semantics(
      button: true,
      selected: selecionada,
      enabled: aoTocar != null,
      child: Material(
        color: fundo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: borda,
            width: (selecionada || (confirmada && ehCorreta)) ? 2 : 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: aoTocar,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: corBadge,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      letra,
                      style: textos.labelLarge?.copyWith(
                        color: corLetra,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      texto,
                      style: textos.bodyLarge?.copyWith(
                        color: context.cores.tinta,
                        fontWeight: selecionada
                            ? FontWeight.w600
                            : FontWeight.w400,
                        height: 1.35,
                      ),
                    ),
                  ),
                  if (iconeFinal != null) ...[
                    const SizedBox(width: 8),
                    Icon(iconeFinal, color: corIcone, size: 22),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CartaoFeedback extends StatelessWidget {
  const _CartaoFeedback({
    required this.acertou,
    required this.explicacao,
    required this.fonte,
  });

  final bool acertou;
  final String explicacao;
  final String fonte;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final fundo = acertou
        ? context.cores.verdeSuave
        : context.cores.revisaoFundo;
    final destaque = acertou
        ? context.cores.destaque
        : context.cores.revisaoTinta;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: destaque.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                acertou ? Icons.check_circle_outline : Icons.school_outlined,
                color: destaque,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  acertou ? 'Resposta correta!' : 'Vamos revisar este conceito',
                  style: textos.titleSmall?.copyWith(
                    color: destaque,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            explicacao,
            style: textos.bodyMedium?.copyWith(
              color: context.cores.tinta,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Fonte: $fonte',
            style: textos.bodySmall?.copyWith(color: context.cores.tintaSuave),
          ),
        ],
      ),
    );
  }
}

class _ResumoResultado extends StatelessWidget {
  const _ResumoResultado({
    required this.modulo,
    required this.quiz,
    required this.acertosTentativa,
    required this.resultado,
    required this.licoesParaRevisar,
    required this.aoRefazer,
    required this.aoConcluir,
  });

  final Modulo modulo;
  final QuizModulo quiz;
  final int acertosTentativa;
  final ResultadoQuiz resultado;
  final Set<String> licoesParaRevisar;
  final VoidCallback aoRefazer;
  final VoidCallback aoConcluir;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final aprovadoAgora = quiz.aprovado(acertosTentativa);
    final total = quiz.totalPerguntas;
    final licoesRevisao = [
      for (final id in licoesParaRevisar) ?modulo.buscarLicao(id),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: aprovadoAgora
                          ? Cores.trofeu
                          : context.cores.revisaoFundo,
                      boxShadow: [
                        BoxShadow(
                          color: aprovadoAgora
                              ? context.cores.trofeuEscuro
                              : context.cores.bordaSuave,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Icon(
                      aprovadoAgora
                          ? Icons.emoji_events
                          : Icons.auto_stories_outlined,
                      size: 40,
                      color: aprovadoAgora
                          ? Cores.sobreTrofeu
                          : context.cores.revisaoTinta,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  aprovadoAgora
                      ? (acertosTentativa == total
                            ? 'Excelente domínio!'
                            : 'Módulo concluído!')
                      : 'Bom treino conceitual!',
                  textAlign: TextAlign.center,
                  style: textos.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Você acertou $acertosTentativa de $total perguntas.',
                  textAlign: TextAlign.center,
                  style: textos.titleMedium?.copyWith(
                    color: context.cores.destaque,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  aprovadoAgora
                      ? 'Você atingiu o critério mínimo (${quiz.minimoAcertos}/$total) '
                            'e consolidou os fundamentos deste módulo.'
                      : 'Para concluir o módulo, é preciso acertar pelo menos '
                            '${quiz.minimoAcertos} de $total perguntas. Revise os '
                            'pontos abaixo e tente novamente quando quiser.',
                  textAlign: TextAlign.center,
                  style: textos.bodyLarge?.copyWith(
                    color: context.cores.tintaSuave,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.cores.cartao,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: context.cores.bordaSuave),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceEvenly,
                    spacing: 16,
                    runSpacing: 12,
                    children: [
                      _Indicador(
                        rotulo: 'Melhor marca',
                        valor: '${resultado.melhorAcertos}/$total',
                      ),
                      _Indicador(
                        rotulo: 'Tentativas',
                        valor: '${resultado.tentativas}',
                      ),
                      _Indicador(
                        rotulo: 'Situação',
                        valor: resultado.aprovado ? 'Aprovado' : 'Em progresso',
                      ),
                    ],
                  ),
                ),
                if (licoesRevisao.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.cores.revisaoFundo,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vale revisar na trilha',
                          style: textos.titleSmall?.copyWith(
                            color: context.cores.revisaoTinta,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final licao in licoesRevisao)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.menu_book_outlined,
                                  size: 18,
                                  color: context.cores.revisaoTinta,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    licao.titulo,
                                    style: textos.bodyMedium?.copyWith(
                                      color: context.cores.tinta,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                onPressed: aoConcluir,
                child: const Text('Voltar para a trilha'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: aoRefazer,
                child: const Text('Refazer quiz'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Indicador extends StatelessWidget {
  const _Indicador({required this.rotulo, required this.valor});

  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Column(
      children: [
        Text(
          valor,
          style: textos.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: context.cores.tinta,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          rotulo,
          style: textos.bodySmall?.copyWith(color: context.cores.tintaSuave),
        ),
      ],
    );
  }
}
