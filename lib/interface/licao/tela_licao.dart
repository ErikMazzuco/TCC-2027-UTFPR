import 'package:material_ui/material_ui.dart';

import '../../dominio/modulo.dart';
import '../icones_licao.dart';
import '../tema.dart';

/// Mostra a lição em páginas curtas com objetivo de aprendizagem e síntese
/// final. Fecha devolvendo verdadeiro quando a pessoa chega ao fim.
class TelaLicao extends StatefulWidget {
  const TelaLicao({super.key, required this.licao});

  final Licao licao;

  @override
  State<TelaLicao> createState() => _TelaLicaoState();
}

class _TelaLicaoState extends State<TelaLicao> {
  int _indice = 0;

  Future<void> _confirmarFechamento() async {
    if (_indice == 0) {
      Navigator.of(context).pop();
      return;
    }
    final sair = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair da lição?'),
        content: const Text(
          'Você ainda não chegou ao final. Ao voltar depois, a leitura '
          'recomeça da primeira página.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continuar lendo'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (sair == true && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final licao = widget.licao;
    final pagina = licao.paginas[_indice];
    final primeira = _indice == 0;
    final ultima = _indice == licao.paginas.length - 1;

    return PopScope(
      canPop: primeira,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) _confirmarFechamento();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Fechar lição',
            onPressed: _confirmarFechamento,
            icon: const Icon(Icons.close),
          ),
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Row(
              children: [
                Expanded(
                  child: TweenAnimationBuilder(
                    tween: Tween(end: (_indice + 1) / licao.paginas.length),
                    duration: const Duration(milliseconds: 300),
                    builder: (_, valor, _) => LinearProgressIndicator(
                      value: valor,
                      minHeight: 10,
                      borderRadius: BorderRadius.circular(5),
                      backgroundColor: context.cores.bloqueado,
                      semanticsLabel:
                          'Página ${_indice + 1} de ${licao.paginas.length}',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${_indice + 1}/${licao.paginas.length}',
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      // No topo, para o texto não mudar de altura a cada página.
                      layoutBuilder: (atual, anteriores) => Stack(
                        alignment: Alignment.topCenter,
                        children: [...anteriores, ?atual],
                      ),
                      child: SingleChildScrollView(
                        key: ValueKey(_indice),
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  iconeDaLicao(licao.id),
                                  color: context.cores.destaque,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    licao.titulo,
                                    style: textos.titleSmall?.copyWith(
                                      color: context.cores.destaque,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (primeira && licao.objetivo != null) ...[
                              const SizedBox(height: 16),
                              _CartaoPedagogico(
                                icone: Icons.track_changes_outlined,
                                titulo: 'Objetivo desta lição',
                                texto: licao.objetivo!,
                                fundo: context.cores.verdeSuave,
                                corDestaque: context.cores.destaque,
                              ),
                            ],
                            const SizedBox(height: 24),
                            Text(
                              pagina.titulo,
                              style: textos.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              pagina.texto,
                              style: textos.titleLarge?.copyWith(
                                fontWeight: FontWeight.w400,
                                height: 1.45,
                              ),
                            ),
                            if (ultima && licao.pontoChave != null) ...[
                              const SizedBox(height: 28),
                              _CartaoPedagogico(
                                icone: Icons.lightbulb_outline,
                                titulo: 'Para lembrar',
                                texto: licao.pontoChave!,
                                fundo: context.cores.trofeuSuave,
                                corDestaque: context.cores.trofeuTexto,
                              ),
                            ],
                            if (ultima) ...[
                              const SizedBox(height: 20),
                              Text(
                                'Adaptado de: ${licao.fonte}',
                                style: textos.bodySmall?.copyWith(
                                  color: context.cores.tintaSuave,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Row(
                      children: [
                        if (_indice > 0) ...[
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => setState(() => _indice--),
                              child: const Text('Voltar'),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          flex: 2,
                          child: FilledButton(
                            onPressed: ultima
                                ? () => Navigator.of(context).pop(true)
                                : () => setState(() => _indice++),
                            child: Text(
                              ultima ? 'Concluir lição' : 'Continuar',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CartaoPedagogico extends StatelessWidget {
  const _CartaoPedagogico({
    required this.icone,
    required this.titulo,
    required this.texto,
    required this.fundo,
    required this.corDestaque,
  });

  final IconData icone;
  final String titulo;
  final String texto;
  final Color fundo;
  final Color corDestaque;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 20, color: corDestaque),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: textos.labelLarge?.copyWith(
                    color: corDestaque,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  texto,
                  style: textos.bodyMedium?.copyWith(
                    color: context.cores.tinta,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
