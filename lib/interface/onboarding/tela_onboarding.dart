import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../marca_app.dart';
import '../privacidade/tela_privacidade.dart';
import '../tema.dart';

/// Apresentação inicial (Onboarding) voltada ao primeiro acesso.
///
/// Introduz a proposta educacional do TCC, a gamificação sem competição
/// punitiva e a transparência sobre onde ficam os dados, segundo a LGPD.
class TelaOnboarding extends StatefulWidget {
  const TelaOnboarding({
    super.key,
    required this.aoConcluir,
    this.rotuloFinal = 'Começar',
    this.contaOnline = false,
  });

  final VoidCallback aoConcluir;
  final String rotuloFinal;

  /// Com a conta online ligada, a última etapa conta que há uma cópia dos
  /// dados no servidor; sem ela, que tudo fica só no aparelho.
  final bool contaOnline;

  @override
  State<TelaOnboarding> createState() => _TelaOnboardingState();
}

class _TelaOnboardingState extends State<TelaOnboarding> {
  final _paginas = PageController();
  int _indice = 0;

  late final List<_EtapaOnboarding> _etapas = [
    ..._etapasFixas,
    widget.contaOnline ? _etapaDadosOnline : _etapaDadosNoAparelho,
  ];

  static const _etapaDadosOnline = _EtapaOnboarding(
    icone: Icons.verified_user_outlined,
    destaque: 'Funciona sem internet · LGPD',
    titulo: 'Seus dados com você',
    descricao:
        'Tudo fica salvo no aparelho e funciona sem internet. Uma cópia vai '
        'para a sua conta online, num servidor no Brasil, para você '
        'continuar em outro aparelho. A senha é protegida por criptografia, '
        'e você pode consultar, exportar ou excluir seus dados quando quiser.',
    mostrarAvisoPrivacidade: true,
  );

  static const _etapaDadosNoAparelho = _EtapaOnboarding(
    icone: Icons.verified_user_outlined,
    destaque: 'Funciona sem internet · LGPD',
    titulo: 'Seus dados ficam neste aparelho',
    descricao:
        'Sua conta, foto e progresso são salvos no aparelho, com senha '
        'protegida por criptografia. Você pode consultar, exportar ou '
        'excluir seus dados quando quiser.',
    mostrarAvisoPrivacidade: true,
  );

  static const _etapasFixas = [
    _EtapaOnboarding(
      icone: null,
      destaque: 'Aprendizado conceitual',
      titulo: 'Entenda os conceitos por trás do movimento',
      descricao:
          'Estude em lições curtas o que é atividade física, intensidade, '
          'exercício físico e capacidades físicas — com base no Guia de '
          'Atividade Física para a População Brasileira e na OMS.',
    ),
    _EtapaOnboarding(
      icone: Icons.emoji_events_outlined,
      destaque: 'Gamificação no seu ritmo',
      titulo: 'Trilhas, quizzes e troféus sem pressão',
      descricao:
          'Responda quizzes com explicações curtas a cada alternativa, ganhe '
          'troféus ligados ao aprendizado e acompanhe sua evolução individual, '
          'sem rankings competitivos. Conteúdo educativo: não substitui '
          'profissionais habilitados.',
    ),
  ];

  @override
  void dispose() {
    _paginas.dispose();
    super.dispose();
  }

  void _irPara(int indice) {
    _paginas.animateToPage(
      indice,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _abrirPrivacidade() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const TelaPrivacidade.aviso()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final ultima = _indice == _etapas.length - 1;

    return Scaffold(
      backgroundColor: context.cores.fundo,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          nomeDoApp,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (!ultima)
            TextButton(
              onPressed: widget.aoConcluir,
              child: const Text('Pular'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _paginas,
                    itemCount: _etapas.length,
                    onPageChanged: (i) => setState(() => _indice = i),
                    itemBuilder: (_, i) {
                      final etapa = _etapas[i];
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const SizedBox(height: 12),
                            if (etapa.icone == null)
                              const EmblemaApp(tamanho: 108)
                            else
                              Container(
                                width: 108,
                                height: 108,
                                decoration: BoxDecoration(
                                  color: context.cores.verdeSuave,
                                  borderRadius: BorderRadius.circular(28),
                                ),
                                child: Icon(
                                  etapa.icone,
                                  size: 52,
                                  color: context.cores.destaque,
                                ),
                              ),
                            const SizedBox(height: 24),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: context.cores.verdeSuave,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                etapa.destaque,
                                style: textos.labelLarge?.copyWith(
                                  color: context.cores.destaque,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              etapa.titulo,
                              textAlign: TextAlign.center,
                              style: textos.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              etapa.descricao,
                              textAlign: TextAlign.center,
                              style: textos.bodyLarge?.copyWith(
                                color: context.cores.tintaSuave,
                                height: 1.5,
                              ),
                            ),
                            if (etapa.mostrarAvisoPrivacidade) ...[
                              const SizedBox(height: 16),
                              TextButton.icon(
                                onPressed: _abrirPrivacidade,
                                icon: const Icon(Icons.privacy_tip_outlined),
                                label: const Text('Ler Aviso de Privacidade'),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        label: 'Etapa ${_indice + 1} de ${_etapas.length}',
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < _etapas.length; i++)
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                width: i == _indice ? 24 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: i == _indice
                                      ? context.cores.destaque
                                      : context.cores.bloqueado,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          if (_indice > 0) ...[
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _irPara(_indice - 1),
                                child: const Text('Voltar'),
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Expanded(
                            flex: 2,
                            child: FilledButton(
                              onPressed: ultima
                                  ? widget.aoConcluir
                                  : () => _irPara(_indice + 1),
                              child: Text(
                                ultima ? widget.rotuloFinal : 'Próximo',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EtapaOnboarding {
  const _EtapaOnboarding({
    required this.icone,
    required this.destaque,
    required this.titulo,
    required this.descricao,
    this.mostrarAvisoPrivacidade = false,
  });

  final IconData? icone;
  final String destaque;
  final String titulo;
  final String descricao;
  final bool mostrarAvisoPrivacidade;
}
