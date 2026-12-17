import 'package:material_ui/material_ui.dart';

import '../../dados/contas_repositorio.dart';
import '../../dados/trilha_inicial.dart';
import '../../dominio/conquista.dart';
import '../../dominio/conta.dart';
import '../../dominio/painel.dart';
import '../tema.dart';

/// Painel do administrador (#48): acompanhamento da turma, só para contas
/// marcadas como administrador no servidor.
///
/// Ordem alfabética e nada de ranking: o painel serve para acompanhar o
/// aprendizado, não para comparar alunos (Seções 2.1.3 e 2.1.4 do TCC).
class TelaPainel extends StatefulWidget {
  const TelaPainel({super.key, required this.contas});

  final ContasRepositorio contas;

  @override
  State<TelaPainel> createState() => _TelaPainelState();
}

class _TelaPainelState extends State<TelaPainel> {
  late Future<List<AlunoPainel>> _alunos = widget.contas.alunosDoPainel();
  String _busca = '';

  Future<void> _recarregar() {
    final novo = widget.contas.alunosDoPainel();
    setState(() {
      _alunos = novo;
    });
    return novo.then((_) {}, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Painel do administrador'),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            onPressed: _recarregar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder(
        future: _alunos,
        builder: (context, carga) {
          if (carga.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (carga.error case final erro?) {
            return _Aviso(
              icone: Icons.cloud_off_outlined,
              titulo: 'Não foi possível abrir o painel',
              texto: erro is ErroConta
                  ? erro.mensagem
                  : 'Tente de novo em instantes.',
              acao: FilledButton(
                onPressed: _recarregar,
                child: const Text('Tentar de novo'),
              ),
            );
          }
          final alunos = carga.requireData;
          if (alunos.isEmpty) {
            return const _Aviso(
              icone: Icons.group_outlined,
              titulo: 'Nenhum aluno ainda',
              texto: 'As contas criadas no app aparecem aqui.',
            );
          }
          final visiveis = alunos.where((a) => a.combina(_busca)).toList();
          return RefreshIndicator(
            onRefresh: _recarregar,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  children: [
                    _ResumoDaTurma(
                      resumo: ResumoTurma.calcular(alunos, trilhaInicial),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        labelText: 'Buscar por nome ou e-mail',
                      ),
                      onChanged: (texto) => setState(() => _busca = texto),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Em ordem alfabética. O painel é só para '
                      'acompanhamento: os alunos não veem uns aos outros.',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: context.cores.tintaSuave),
                    ),
                    const SizedBox(height: 8),
                    if (visiveis.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          'Nenhum aluno com esse nome ou e-mail.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    for (final aluno in visiveis) _LinhaAluno(aluno: aluno),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ResumoDaTurma extends StatelessWidget {
  const _ResumoDaTurma({required this.resumo});

  final ResumoTurma resumo;

  @override
  Widget build(BuildContext context) {
    final indicadores = [
      (Icons.group_outlined, '${resumo.alunos}', 'alunos'),
      (Icons.flag_outlined, '${resumo.comecaram}', 'começaram a trilha'),
      (
        Icons.menu_book_outlined,
        '${resumo.concluiramLicoes}',
        'concluíram as lições',
      ),
      (
        Icons.verified_outlined,
        '${resumo.aprovadosNoQuiz}',
        'aprovados no quiz',
      ),
    ];
    return LayoutBuilder(
      builder: (context, espaco) {
        final porLinha = espaco.maxWidth >= 600 ? 4 : 2;
        final largura = (espaco.maxWidth - 8 * (porLinha - 1)) / porLinha;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (icone, valor, rotulo) in indicadores)
              SizedBox(
                width: largura,
                child: _Indicador(icone: icone, valor: valor, rotulo: rotulo),
              ),
          ],
        );
      },
    );
  }
}

class _Indicador extends StatelessWidget {
  const _Indicador({
    required this.icone,
    required this.valor,
    required this.rotulo,
  });

  final IconData icone;
  final String valor;
  final String rotulo;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.cores.cartao,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: context.cores.bordaSuave),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icone, color: context.cores.destaque, size: 20),
            const SizedBox(height: 6),
            Text(
              valor,
              style: textos.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: context.cores.tinta,
              ),
            ),
            Text(
              rotulo,
              style: textos.bodySmall?.copyWith(
                color: context.cores.tintaSuave,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinhaAluno extends StatelessWidget {
  const _LinhaAluno({required this.aluno});

  final AlunoPainel aluno;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final resumo = aluno.resumo(trilhaInicial);
    final total = resumo.totalLicoesDisponiveis;
    return Card(
      margin: const EdgeInsets.only(top: 8),
      elevation: 0,
      color: context.cores.cartao,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: context.cores.bordaSuave),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TelaAlunoPainel(aluno: aluno),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Iniciais(nome: aluno.nome),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          aluno.nome,
                          style: textos.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          aluno.email,
                          style: textos.bodySmall?.copyWith(
                            color: context.cores.tintaSuave,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Text(
                    quando(aluno.ultimaAtividade),
                    style: textos.bodySmall?.copyWith(
                      color: context.cores.tintaSuave,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _Selo(
                    'Nível ${resumo.nivel.numero} · ${resumo.pontos} pts',
                    destaque: true,
                  ),
                  _Selo('Lições ${resumo.licoesConcluidas}/$total'),
                  if (resumo.totalDesafiosDisponiveis > 0)
                    _Selo(
                      resumo.desafiosConcluidos > 0
                          ? 'Desafio feito'
                          : 'Desafio não feito',
                    ),
                  _Selo(
                    resumo.quizzesAprovados > 0
                        ? 'Quiz aprovado'
                        : aluno.progresso.quizzes.isEmpty
                        ? 'Quiz não feito'
                        : 'Quiz não aprovado',
                  ),
                  _Selo(
                    'Troféus ${resumo.trofeusConquistados}/'
                    '${resumo.totalTrofeus}',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: total == 0 ? 0 : resumo.licoesConcluidas / total,
                minHeight: 6,
                borderRadius: BorderRadius.circular(6),
                backgroundColor: context.cores.bloqueado,
                semanticsLabel:
                    '${resumo.licoesConcluidas} de $total lições concluídas',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Detalhe de um aluno: lições, quiz, troféus e datas da conta.
class TelaAlunoPainel extends StatelessWidget {
  const TelaAlunoPainel({super.key, required this.aluno});

  final AlunoPainel aluno;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final resumo = aluno.resumo(trilhaInicial);
    final titulo = textos.titleMedium?.copyWith(fontWeight: FontWeight.w800);

    return Scaffold(
      appBar: AppBar(title: Text(aluno.nome)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Row(
                children: [
                  _Iniciais(nome: aluno.nome, tamanho: 56),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          aluno.nome,
                          style: textos.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SelectableText(
                          aluno.email,
                          style: textos.bodyMedium?.copyWith(
                            color: context.cores.tintaSuave,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _Selo('Nível ${resumo.nivel.numero}', destaque: true),
                  _Selo(resumo.nivel.titulo),
                  _Selo('${resumo.pontos} pontos'),
                ],
              ),
              const SizedBox(height: 24),
              for (final modulo in trilhaInicial.where(
                (m) => m.disponivel,
              )) ...[
                Text(
                  'Módulo ${modulo.numero}: ${modulo.titulo}',
                  style: titulo,
                ),
                const SizedBox(height: 4),
                for (final licao in modulo.licoes)
                  _LinhaDetalhe(
                    feito: aluno.progresso.licoes.containsKey(licao.id),
                    titulo: licao.titulo,
                    detalhe: switch (aluno.progresso.licoes[licao.id]) {
                      final data? => 'Concluída em ${dataCurta(data)}',
                      null => 'Não concluída',
                    },
                  ),
                if (modulo.desafio case final desafio?)
                  _LinhaDetalhe(
                    feito: aluno.progresso.licoes.containsKey(desafio.id),
                    titulo: 'Desafio: ${desafio.titulo}',
                    detalhe: switch (aluno.progresso.licoes[desafio.id]) {
                      final data? => 'Concluído em ${dataCurta(data)}',
                      null => 'Não concluído',
                    },
                  ),
                if (modulo.quiz case final quiz?)
                  _LinhaDetalhe(
                    feito: aluno.progresso.quizzes[quiz.id]?.aprovado ?? false,
                    titulo: 'Quiz do módulo ${modulo.numero}',
                    detalhe: switch (aluno.progresso.quizzes[quiz.id]) {
                      final r? =>
                        '${r.aprovado ? 'Aprovado' : 'Não aprovado'} · '
                            'melhor resultado ${r.melhorAcertos} de '
                            '${r.totalPerguntas} · ${r.tentativas} '
                            '${r.tentativas == 1 ? 'tentativa' : 'tentativas'}',
                      null => 'Ainda não respondido',
                    },
                  ),
                const SizedBox(height: 16),
              ],
              Text('Troféus', style: titulo),
              const SizedBox(height: 4),
              for (final conquista in Conquista.visiveis)
                _LinhaDetalhe(
                  feito: aluno.progresso.conquistas.containsKey(conquista),
                  titulo: conquista.titulo,
                  detalhe: switch (aluno.progresso.conquistas[conquista]) {
                    final data? => 'Conquistado em ${dataCurta(data)}',
                    null => 'Ainda não conquistado',
                  },
                ),
              const SizedBox(height: 16),
              Text('Conta', style: titulo),
              const SizedBox(height: 4),
              _LinhaDetalhe(
                titulo: 'Criada em',
                detalhe: dataCurta(aluno.criadoEm),
              ),
              _LinhaDetalhe(
                titulo: 'Último login',
                detalhe: switch (aluno.ultimoAcesso) {
                  final data? => dataCurta(data),
                  null => 'Nunca entrou de novo',
                },
              ),
              _LinhaDetalhe(
                titulo: 'Última atividade',
                detalhe: dataCurta(aluno.ultimaAtividade),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinhaDetalhe extends StatelessWidget {
  const _LinhaDetalhe({
    required this.titulo,
    required this.detalhe,
    this.feito,
  });

  final String titulo;
  final String detalhe;

  /// Nulo: linha informativa, sem ícone de feito/não feito.
  final bool? feito;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: switch (feito) {
        true => Icon(Icons.check_circle, color: context.cores.destaque),
        false => Icon(
          Icons.radio_button_unchecked,
          color: context.cores.bloqueadoEscuro,
        ),
        null => null,
      },
      title: Text(titulo),
      subtitle: Text(detalhe),
    );
  }
}

class _Selo extends StatelessWidget {
  const _Selo(this.texto, {this.destaque = false});

  final String texto;
  final bool destaque;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: destaque ? context.cores.verdeSuave : context.cores.fundo,
        borderRadius: BorderRadius.circular(20),
        border: destaque ? null : Border.all(color: context.cores.bordaSuave),
      ),
      child: Text(
        texto,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: destaque ? context.cores.destaque : context.cores.tinta,
          fontWeight: destaque ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
    );
  }
}

class _Iniciais extends StatelessWidget {
  const _Iniciais({required this.nome, this.tamanho = 40});

  final String nome;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final partes = nome.trim().split(RegExp(r'\s+'));
    final iniciais = [
      partes.first,
      if (partes.length > 1) partes.last,
    ].map((p) => p.isEmpty ? '' : p[0].toUpperCase()).join();
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: tamanho / 2,
        backgroundColor: Cores.verde,
        foregroundColor: Colors.white,
        child: Text(
          iniciais,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: tamanho * 0.36,
          ),
        ),
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({
    required this.icone,
    required this.titulo,
    required this.texto,
    this.acao,
  });

  final IconData icone;
  final String titulo;
  final String texto;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icone, size: 48, color: context.cores.tintaSuave),
              const SizedBox(height: 12),
              Text(
                titulo,
                style: textos.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(texto, textAlign: TextAlign.center),
              if (acao case final acao?) ...[const SizedBox(height: 16), acao],
            ],
          ),
        ),
      ),
    );
  }
}

/// 07/12/2026.
String dataCurta(DateTime data) =>
    '${data.day.toString().padLeft(2, '0')}/'
    '${data.month.toString().padLeft(2, '0')}/${data.year}';

/// "hoje", "ontem", "há 3 dias" ou a data, para a lista.
String quando(DateTime data, {DateTime? agora}) {
  final hoje = DateUtils.dateOnly(agora ?? DateTime.now());
  final dias = hoje.difference(DateUtils.dateOnly(data)).inDays;
  return switch (dias) {
    <= 0 => 'hoje',
    1 => 'ontem',
    < 7 => 'há $dias dias',
    _ => dataCurta(data),
  };
}
