import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../dados/conquistas_repositorio.dart';
import '../../dados/contas_repositorio.dart';
import '../../dados/progresso_repositorio.dart';
import '../../dados/trilha_inicial.dart';
import '../../dominio/conquista.dart';
import '../../dominio/conta.dart';
import '../../dominio/progresso.dart';
import '../../dominio/rede_social.dart';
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
          'você vai precisar do seu e-mail e da sua senha.',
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
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Cores.verde, Cores.verde, Cores.fundo, Cores.fundo],
          stops: [0, 0.5, 0.5, 1],
        ),
      ),
      child: _corpo(context),
    );
  }

  Widget _corpo(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _Cabecalho(conta: conta),
          // Material (e não uma cor simples) para o toque dos itens aparecer.
          Material(
            color: Cores.fundo,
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
                    redes: conta.redes,
                    resumo: resumoProgresso,
                    aoAbrir: (link) => _abrirLink(context, link),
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
          'você vai precisar do seu e-mail e da sua senha.',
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
              _Cabecalho(conta: _conta),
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
                        redes: _conta.redes,
                        resumo: widget.resumoProgresso,
                        aoAbrir: _abrirLink,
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
  const _Cabecalho({required this.conta});

  final Conta conta;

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
              ],
            ),
          ),
          Container(
            height: 24,
            decoration: const BoxDecoration(
              color: Cores.fundo,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Sobre extends StatelessWidget {
  const _Sobre({
    required this.redes,
    required this.resumo,
    required this.aoAbrir,
    required this.aoEditar,
    required this.aoAbrirPrivacidade,
    required this.aoReverOnboarding,
    required this.aoSair,
    this.aoAbrirTrofeus,
    this.aoAbrirPainel,
  });

  final Map<RedeSocial, String> redes;
  final ResumoProgresso? resumo;
  final ValueChanged<String> aoAbrir;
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
          Text(
            'Seu progresso',
            style: textos.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Cores.cartao,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Cores.bordaSuave),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nível ${dados.nivel.numero} · ${dados.nivel.titulo}',
                  style: textos.titleSmall?.copyWith(
                    color: Cores.verde,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${dados.licoesConcluidas} de ${dados.totalLicoesDisponiveis} '
                  'lições · ${dados.quizzesAprovados} de '
                  '${dados.totalQuizzesDisponiveis} quiz · '
                  '${dados.pontos} pontos de aprendizagem',
                  style: textos.bodyMedium?.copyWith(color: Cores.tintaSuave),
                ),
                if (aoAbrirTrofeus != null) ...[
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: aoAbrirTrofeus,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: const Icon(Icons.emoji_events_outlined, size: 18),
                    label: Text(
                      'Ver troféus (${dados.trofeusConquistados}/${dados.totalTrofeus})',
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
        Text(
          'Redes sociais',
          style: textos.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (redes.isEmpty) ...[
          Text(
            'Você ainda não colocou nenhuma rede.',
            style: textos.bodyLarge?.copyWith(color: Cores.tintaSuave),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: aoEditar,
            child: const Text('Adicionar redes'),
          ),
        ],
        for (final rede in RedeSocial.values)
          if (redes[rede] case final link?)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: IconeRede(rede),
              title: Text(rede.nome),
              subtitle: Text(
                link.replaceFirst(RegExp(r'^https?://(www\.)?'), ''),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.open_in_new, size: 18),
              onTap: () => aoAbrir(link),
            ),
        const SizedBox(height: 24),
        Text(
          'Privacidade e aplicativo',
          style: textos.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        if (aoAbrirPainel case final abrir?)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.admin_panel_settings_outlined,
              color: Cores.verde,
            ),
            title: const Text('Painel do administrador'),
            subtitle: const Text('Acompanhar o progresso dos alunos'),
            trailing: const Icon(Icons.chevron_right),
            onTap: abrir,
          ),
        const LinhaSincronizacao(),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.privacy_tip_outlined, color: Cores.verde),
          title: const Text('Privacidade e dados (LGPD)'),
          subtitle: const Text(
            'Consultar, exportar ou excluir sua conta e seus dados',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: aoAbrirPrivacidade,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.slideshow_outlined, color: Cores.verde),
          title: const Text('Rever apresentação'),
          subtitle: const Text('Como funciona a trilha e a gamificação'),
          trailing: const Icon(Icons.chevron_right),
          onTap: aoReverOnboarding,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Cores.verdeSuave,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            avisoEducativoTcc,
            style: textos.bodySmall?.copyWith(color: Cores.tinta, height: 1.4),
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
