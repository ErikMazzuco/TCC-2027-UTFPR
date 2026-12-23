import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../dados/conquistas_repositorio.dart';
import '../../dados/contas_repositorio.dart';
import '../../dados/progresso_repositorio.dart';
import '../../dados/trilha_inicial.dart';
import '../../dominio/conquista.dart';
import '../../dominio/conta.dart';
import '../../dominio/preferencia_tema.dart';
import '../../dominio/progresso.dart';
import '../../dominio/rede_social.dart';
import '../controle_tema.dart';
import '../onboarding/tela_onboarding.dart';
import '../painel/tela_painel.dart';
import '../privacidade/tela_privacidade.dart';
import '../sincronizacao.dart';
import '../tema.dart';
import 'aba_trofeus.dart';
import 'avatar.dart';
import 'icone_rede.dart';
import 'tela_editar_perfil.dart';

enum AbaPerfil { sobre, trofeus }

/// Conteúdo do perfil reutilizável tanto na aba Perfil da navegação principal
/// quanto na tela independente [TelaPerfil].
class CorpoPerfil extends StatelessWidget {
  const CorpoPerfil({
    super.key,
    required this.conta,
    required this.contas,
    required this.conquistas,
    required this.progresso,
    required this.aoAlterarConta,
    required this.aoSair,
    this.aoExcluirConta,
    this.resumoProgresso,
    this.aoEditar,
    this.aoAbrirTrofeus,
  });

  final Conta conta;
  final ContasRepositorio contas;
  final ConquistasRepositorio conquistas;
  final ProgressoRepositorio progresso;
  final ResumoProgresso? resumoProgresso;
  final ValueChanged<Conta> aoAlterarConta;
  final VoidCallback aoSair;
  final VoidCallback? aoExcluirConta;
  final VoidCallback? aoEditar;
  final VoidCallback? aoAbrirTrofeus;

  Future<void> _editar(BuildContext context) async {
    if (aoEditar != null) {
      aoEditar!();
      return;
    }
    final alterada = await Navigator.of(context).push(
      MaterialPageRoute<Conta>(
        builder: (_) => TelaEditarPerfil(conta: conta, contas: contas),
      ),
    );
    if (alterada != null) aoAlterarConta(alterada);
  }

  void _abrirPrivacidade(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TelaPrivacidade.central(
          conta: conta,
          contas: contas,
          progresso: progresso,
          conquistas: conquistas,
          aoAlterarConta: aoAlterarConta,
          aoExcluirConta: () {
            Navigator.of(context).popUntil((rota) => rota.isFirst);
            (aoExcluirConta ?? aoSair)();
          },
        ),
      ),
    );
  }

  void _reverOnboarding(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => TelaOnboarding(
          rotuloFinal: 'Voltar ao perfil',
          contaOnline: contas.nuvemAtiva,
          aoConcluir: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  Future<void> _confirmarSaida(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair da conta?'),
        content: const Text(
          'Seu progresso continua salvo neste aparelho. Para entrar de novo, '
          'você vai precisar do seu e-mail e da sua senha, ou da sua conta do '
          'Google.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (confirmar != true || !context.mounted) return;
    aoSair();
  }

  Future<void> _abrirLink(BuildContext context, String link) async {
    var abriu = false;
    try {
      abriu = await launchUrl(
        Uri.parse(link),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      debugPrint('$e');
    }
    if (abriu || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Não foi possível abrir o link.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ao puxar além do topo, aparece o verde do cabeçalho (e não uma faixa
    // clara entre a barra e o cabeçalho); além do fim, o fundo claro.
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Cores.verde,
            Cores.verde,
            context.cores.fundo,
            context.cores.fundo,
          ],
          stops: const [0, 0.5, 0.5, 1],
        ),
      ),
      child: _corpo(context),
    );
  }

  Widget _corpo(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _Cabecalho(
            conta: conta,
            aoAbrirRede: (link) => _abrirLink(context, link),
          ),
          // Material (e não uma cor simples) para o toque dos itens aparecer.
          Material(
            color: context.cores.fundo,
            child: Container(
              width: double.infinity,
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    16,
                    24,
                    32 + margemDaBarra(context),
                  ),
                  child: _Sobre(
                    resumo: resumoProgresso,
                    aoEditar: () => _editar(context),
                    aoAbrirTrofeus: aoAbrirTrofeus,
                    aoAbrirPrivacidade: () => _abrirPrivacidade(context),
                    aoReverOnboarding: () => _reverOnboarding(context),
                    aoAbrirPainel: contas.administrador
                        ? () => abrirPainel(context, contas)
                        : null,
                    aoSair: () => _confirmarSaida(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TelaPerfil extends StatefulWidget {
  const TelaPerfil({
    super.key,
    required this.conta,
    required this.contas,
    required this.conquistas,
    required this.progresso,
    required this.aoAlterarConta,
    required this.aoSair,
    this.aoExcluirConta,
    this.resumoProgresso,
    this.abaInicial = AbaPerfil.sobre,
  });

  final Conta conta;
  final ContasRepositorio contas;
  final ConquistasRepositorio conquistas;
  final ProgressoRepositorio progresso;
  final ResumoProgresso? resumoProgresso;
  final ValueChanged<Conta> aoAlterarConta;
  final VoidCallback aoSair;
  final VoidCallback? aoExcluirConta;
  final AbaPerfil abaInicial;

  @override
  State<TelaPerfil> createState() => _TelaPerfilState();
}

class _TelaPerfilState extends State<TelaPerfil>
    with SingleTickerProviderStateMixin {
  late final _abas = TabController(
    length: AbaPerfil.values.length,
    initialIndex: widget.abaInicial.index,
    vsync: this,
  );
  late Conta _conta = widget.conta;
  late Future<Map<Conquista, DateTime>> _obtidas = widget.conquistas.obtidas(
    _conta.id,
  );

  @override
  void dispose() {
    _abas.dispose();
    super.dispose();
  }

  void _recarregarTrofeus() {
    setState(() {
      _obtidas = widget.conquistas.obtidas(_conta.id);
    });
  }

  Future<void> _editar() async {
    final alterada = await Navigator.of(context).push(
      MaterialPageRoute<Conta>(
        builder: (_) => TelaEditarPerfil(conta: _conta, contas: widget.contas),
      ),
    );
    if (alterada == null || !mounted) return;
    setState(() => _conta = alterada);
    widget.aoAlterarConta(alterada);
  }

  void _abrirPrivacidade() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TelaPrivacidade.central(
          conta: _conta,
          contas: widget.contas,
          progresso: widget.progresso,
          conquistas: widget.conquistas,
          aoAlterarConta: (atualizada) {
            setState(() => _conta = atualizada);
            widget.aoAlterarConta(atualizada);
          },
          aoExcluirConta: () {
            Navigator.of(context).popUntil((rota) => rota.isFirst);
            (widget.aoExcluirConta ?? widget.aoSair)();
          },
        ),
      ),
    );
  }

  void _reverOnboarding() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => TelaOnboarding(
          rotuloFinal: 'Voltar ao perfil',
          contaOnline: widget.contas.nuvemAtiva,
          aoConcluir: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  Future<void> _confirmarSaida() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair da conta?'),
        content: const Text(
          'Seu progresso continua salvo neste aparelho. Para entrar de novo, '
          'você vai precisar do seu e-mail e da sua senha, ou da sua conta do '
          'Google.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;
    Navigator.of(context).pop();
    widget.aoSair();
  }

  Future<void> _abrirLink(String link) async {
    var abriu = false;
    try {
      abriu = await launchUrl(
        Uri.parse(link),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      debugPrint('$e');
    }
    if (abriu || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Não foi possível abrir o link.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Cores.verde,
        foregroundColor: Colors.white,
        scrolledUnderElevation: 0,
        title: const Text('Perfil'),
        actions: [
          IconButton(
            tooltip: 'Editar perfil',
            onPressed: _editar,
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _Cabecalho(conta: _conta, aoAbrirRede: _abrirLink),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: TabBar(
                  controller: _abas,
                  tabs: const [
                    Tab(text: 'Sobre'),
                    Tab(text: 'Troféus'),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                  child: ListenableBuilder(
                    listenable: _abas,
                    builder: (_, _) => switch (AbaPerfil.values[_abas.index]) {
                      AbaPerfil.sobre => _Sobre(
                        resumo: widget.resumoProgresso,
                        aoEditar: _editar,
                        aoAbrirPrivacidade: _abrirPrivacidade,
                        aoReverOnboarding: _reverOnboarding,
                        aoAbrirPainel: widget.contas.administrador
                            ? () => abrirPainel(context, widget.contas)
                            : null,
                        aoSair: _confirmarSaida,
                      ),
                      AbaPerfil.trofeus => _carregarTrofeus(),
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _carregarTrofeus() {
    return FutureBuilder(
      future: _obtidas,
      builder: (_, carga) {
        if (carga.hasError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Não foi possível carregar seus troféus.'),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _recarregarTrofeus,
                child: const Text('Tentar de novo'),
              ),
            ],
          );
        }
        final obtidas = carga.data;
        return obtidas == null
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              )
            : AbaTrofeus(obtidas: obtidas);
      },
    );
  }
}

/// Topo verde que termina na borda arredondada do painel claro.
class _Cabecalho extends StatelessWidget {
  const _Cabecalho({required this.conta, required this.aoAbrirRede});

  final Conta conta;
  final ValueChanged<String> aoAbrirRede;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      color: Cores.verde,
      child: Column(
        children: [
          const SizedBox(height: 8),
          AvatarConta(
            nome: conta.nome,
            foto: conta.foto,
            raio: 48,
            claro: true,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              children: [
                Text(
                  conta.nome,
                  textAlign: TextAlign.center,
                  style: textos.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  conta.email,
                  textAlign: TextAlign.center,
                  style: textos.bodyLarge?.copyWith(color: Colors.white),
                ),
                if (conta.redes.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  _IconesDasRedes(redes: conta.redes, aoAbrir: aoAbrirRede),
                ],
              ],
            ),
          ),
          Container(
            height: 24,
            decoration: BoxDecoration(
              color: context.cores.fundo,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Só o ícone de cada rede cadastrada, na ordem fixa das redes. O nome vai
/// na dica (ao segurar ou passar o mouse) e no leitor de tela.
class _IconesDasRedes extends StatelessWidget {
  const _IconesDasRedes({required this.redes, required this.aoAbrir});

  final Map<RedeSocial, String> redes;
  final ValueChanged<String> aoAbrir;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        for (final rede in RedeSocial.values)
          if (redes[rede] case final link?)
            Tooltip(
              message: rede.nome,
              excludeFromSemantics: true,
              child: Semantics(
                button: true,
                label: 'Abrir ${rede.nome}',
                excludeSemantics: true,
                child: Material(
                  color: Colors.white.withValues(alpha: 0.14),
                  shape: CircleBorder(
                    side: BorderSide(
                      color: Colors.white.withValues(alpha: 0.28),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => aoAbrir(link),
                    child: SizedBox.square(
                      // Área de toque de 44 px, mesmo com o ícone pequeno.
                      dimension: 44,
                      child: Center(
                        child: IconeRede(rede, cor: Colors.white, tamanho: 18),
                      ),
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

/// Troféus no cartão de nível: só o ícone e a contagem, em formato de botão.
class _BotaoTrofeus extends StatelessWidget {
  const _BotaoTrofeus({
    required this.conquistados,
    required this.total,
    required this.aoTocar,
  });

  final int conquistados;
  final int total;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Ver troféus',
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: 'Ver troféus: $conquistados de $total conquistados',
        excludeSemantics: true,
        child: Material(
          color: context.cores.trofeuSuave,
          shape: const StadiumBorder(side: BorderSide(color: Cores.trofeu)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: aoTocar,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.emoji_events,
                      size: 20,
                      color: context.cores.trofeuTexto,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$conquistados/$total',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: context.cores.tinta,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: context.cores.trofeuTexto,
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

/// Tema claro, escuro ou automático (#56). Some nos testes sem o app inteiro.
class _EscolhaDoTema extends StatelessWidget {
  const _EscolhaDoTema();

  @override
  Widget build(BuildContext context) {
    final controle = ControleDeTema.maybeOf(context);
    if (controle == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.contrast, color: context.cores.destaque),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  'Tema',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<PreferenciaTema>(
              showSelectedIcon: false,
              segments: [
                for (final opcao in PreferenciaTema.values)
                  ButtonSegment(value: opcao, label: Text(opcao.rotulo)),
              ],
              selected: {controle.atual},
              onSelectionChanged: (escolha) =>
                  controle.aoEscolher(escolha.first),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Automático segue o tema claro ou escuro do aparelho.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: context.cores.tintaSuave),
          ),
        ],
      ),
    );
  }
}

class _Sobre extends StatelessWidget {
  const _Sobre({
    required this.resumo,
    required this.aoEditar,
    required this.aoAbrirPrivacidade,
    required this.aoReverOnboarding,
    required this.aoSair,
    this.aoAbrirTrofeus,
    this.aoAbrirPainel,
  });

  final ResumoProgresso? resumo;
  final VoidCallback aoEditar;
  final VoidCallback aoAbrirPrivacidade;
  final VoidCallback aoReverOnboarding;
  final VoidCallback aoSair;
  final VoidCallback? aoAbrirTrofeus;

  /// Só para administrador (#48).
  final VoidCallback? aoAbrirPainel;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (resumo case final dados?) ...[
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            decoration: BoxDecoration(
              color: context.cores.cartao,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: context.cores.bordaSuave),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nível ${dados.nivel.numero} · ${dados.nivel.titulo}',
                        style: textos.titleSmall?.copyWith(
                          color: context.cores.destaque,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${dados.pontos} pts · ${dados.licoesConcluidas}/'
                        '${dados.totalLicoesDisponiveis} lições · '
                        '${dados.quizzesAprovados}/'
                        '${dados.totalQuizzesDisponiveis} quiz',
                        style: textos.bodySmall?.copyWith(
                          color: context.cores.tintaSuave,
                        ),
                      ),
                    ],
                  ),
                ),
                if (aoAbrirTrofeus case final abrir?) ...[
                  const SizedBox(width: 12),
                  _BotaoTrofeus(
                    conquistados: dados.trofeusConquistados,
                    total: dados.totalTrofeus,
                    aoTocar: abrir,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
        Text(
          'Privacidade e aplicativo',
          style: textos.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        if (aoAbrirPainel case final abrir?)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              Icons.admin_panel_settings_outlined,
              color: context.cores.destaque,
            ),
            title: const Text('Painel do administrador'),
            subtitle: const Text('Acompanhar o progresso dos alunos'),
            trailing: const Icon(Icons.chevron_right),
            onTap: abrir,
          ),
        const LinhaSincronizacao(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            Icons.privacy_tip_outlined,
            color: context.cores.destaque,
          ),
          title: const Text('Privacidade e dados (LGPD)'),
          subtitle: const Text(
            'Consultar, exportar ou excluir sua conta e seus dados',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: aoAbrirPrivacidade,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            Icons.slideshow_outlined,
            color: context.cores.destaque,
          ),
          title: const Text('Rever apresentação'),
          subtitle: const Text('Como funciona a trilha e a gamificação'),
          trailing: const Icon(Icons.chevron_right),
          onTap: aoReverOnboarding,
        ),
        const _EscolhaDoTema(),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.cores.verdeSuave,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            avisoEducativoTcc,
            style: textos.bodySmall?.copyWith(
              color: context.cores.tinta,
              height: 1.4,
            ),
          ),
        ),
        const SizedBox(height: 20),
        TextButton.icon(
          onPressed: aoSair,
          icon: const Icon(Icons.logout),
          label: const Text('Sair da conta'),
        ),
      ],
    );
  }
}

void abrirPainel(BuildContext context, ContasRepositorio contas) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => TelaPainel(contas: contas)));
}
