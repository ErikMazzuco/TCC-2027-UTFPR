import 'package:flutter/material.dart';

import '../../dominio/modulo.dart';
import '../icones_licao.dart';
import '../tema.dart';

/// Mostra a lição em páginas curtas. Fecha devolvendo verdadeiro quando a
/// pessoa chega ao fim.
class TelaLicao extends StatefulWidget {
  const TelaLicao({super.key, required this.licao});

  final Licao licao;

  @override
  State<TelaLicao> createState() => _TelaLicaoState();
}

class _TelaLicaoState extends State<TelaLicao> {
  int _indice = 0;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    final licao = widget.licao;
    final pagina = licao.paginas[_indice];
    final ultima = _indice == licao.paginas.length - 1;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Fechar lição',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
        ),
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 24),
          child: TweenAnimationBuilder(
            tween: Tween(end: (_indice + 1) / licao.paginas.length),
            duration: const Duration(milliseconds: 300),
            builder: (_, valor, _) => LinearProgressIndicator(
              value: valor,
              minHeight: 12,
              borderRadius: BorderRadius.circular(6),
              backgroundColor: Cores.bloqueado,
              semanticsLabel:
                  'Página ${_indice + 1} de ${licao.paginas.length}',
            ),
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
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(iconeDaLicao(licao.id), color: Cores.verde),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  licao.titulo,
                                  style: textos.titleSmall?.copyWith(
                                    color: Cores.verde,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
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
                          if (ultima) ...[
                            const SizedBox(height: 32),
                            Text(
                              'Adaptado de: ${licao.fonte}',
                              style: textos.bodySmall?.copyWith(
                                color: Cores.tintaSuave,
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
                          child: Text(ultima ? 'Concluir lição' : 'Continuar'),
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
    );
  }
}
