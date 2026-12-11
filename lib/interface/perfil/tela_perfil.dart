import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../dados/conquistas_repositorio.dart';
import '../../dados/contas_repositorio.dart';
import '../../dominio/conquista.dart';
import '../../dominio/conta.dart';
import '../../dominio/rede_social.dart';
import '../tema.dart';
import 'aba_trofeus.dart';
import 'avatar.dart';
import 'icone_rede.dart';
import 'tela_editar_perfil.dart';

enum AbaPerfil { sobre, trofeus }

class TelaPerfil extends StatefulWidget {
  const TelaPerfil({
    super.key,
    required this.conta,
    required this.contas,
    required this.conquistas,
    required this.aoAlterarConta,
    required this.aoSair,
    this.abaInicial = AbaPerfil.sobre,
  });

  final Conta conta;
  final ContasRepositorio contas;
  final ConquistasRepositorio conquistas;
  final ValueChanged<Conta> aoAlterarConta;
  final VoidCallback aoSair;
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
  late final Future<Map<Conquista, DateTime>> _obtidas = widget.conquistas
      .obtidas(_conta.id);

  @override
  void dispose() {
    _abas.dispose();
    super.dispose();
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

  void _sair() {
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
      body: SingleChildScrollView(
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
                      aoAbrir: _abrirLink,
                      aoEditar: _editar,
                      aoSair: _sair,
                    ),
                    AbaPerfil.trofeus => _carregarTrofeus(),
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _carregarTrofeus() {
    return FutureBuilder(
      future: _obtidas,
      builder: (_, carga) {
        if (carga.hasError) {
          return const Text('Não foi possível carregar seus troféus.');
        }
        final obtidas = carga.data;
        return obtidas == null
            ? const Center(child: CircularProgressIndicator())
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
    required this.aoAbrir,
    required this.aoEditar,
    required this.aoSair,
  });

  final Map<RedeSocial, String> redes;
  final ValueChanged<String> aoAbrir;
  final VoidCallback aoEditar;
  final VoidCallback aoSair;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
        TextButton.icon(
          onPressed: aoSair,
          icon: const Icon(Icons.logout),
          label: const Text('Sair da conta'),
        ),
      ],
    );
  }
}
