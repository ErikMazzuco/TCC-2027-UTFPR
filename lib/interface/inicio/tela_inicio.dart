import 'package:flutter/material.dart';

import '../../app.dart';
import '../../dados/trilha_inicial.dart';
import '../../dominio/conta.dart';
import '../../dominio/modulo.dart';
import '../tema.dart';
import 'item_trilha.dart';

class TelaInicio extends StatelessWidget {
  const TelaInicio({super.key, required this.conta, required this.aoSair});

  final Conta conta;
  final VoidCallback aoSair;

  void _abrirModulo(BuildContext context, Modulo modulo) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _DetalhesModulo(modulo: modulo),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          nomeDoApp,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          _BotaoPerfil(conta: conta, aoSair: aoSair),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                children: [
                  Text(
                    'Olá, ${conta.primeiroNome}!',
                    textAlign: TextAlign.center,
                    style: textos.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Sua trilha de aprendizagem',
                    style: textos.bodyLarge?.copyWith(color: Cores.tintaSuave),
                  ),
                  const SizedBox(height: 32),
                  for (final (indice, modulo) in trilhaInicial.indexed) ...[
                    if (indice > 0) const ConectorTrilha(),
                    ItemTrilha(
                      modulo: modulo,
                      aoTocar: modulo.disponivel
                          ? () => _abrirModulo(context, modulo)
                          : null,
                    ),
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

class _BotaoPerfil extends StatelessWidget {
  const _BotaoPerfil({required this.conta, required this.aoSair});

  final Conta conta;
  final VoidCallback aoSair;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<void>(
      tooltip: 'Perfil',
      position: PopupMenuPosition.under,
      itemBuilder: (_) => [
        PopupMenuItem(
          enabled: false,
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            textColor: Cores.tinta,
            title: Text(conta.nome),
            subtitle: Text(conta.email),
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(onTap: aoSair, child: const Text('Sair')),
      ],
      child: CircleAvatar(
        backgroundColor: Cores.verde,
        child: Text(
          conta.nome.characters.first.toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _DetalhesModulo extends StatelessWidget {
  const _DetalhesModulo({required this.modulo});

  final Modulo modulo;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Módulo ${modulo.numero}',
              style: textos.labelLarge?.copyWith(color: Cores.verde),
            ),
            const SizedBox(height: 4),
            Text(
              modulo.titulo,
              style: textos.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            Text('Objetivo', style: textos.titleSmall),
            const SizedBox(height: 4),
            Text(modulo.objetivo, style: textos.bodyLarge),
            const SizedBox(height: 16),
            Text('O que você vai ver', style: textos.titleSmall),
            for (final topico in modulo.topicos)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.menu_book_outlined,
                  color: Cores.verde,
                ),
                title: Text(topico),
              ),
            const SizedBox(height: 8),
            Text(
              'As lições deste módulo ainda estão em construção.',
              style: textos.bodyMedium?.copyWith(color: Cores.tintaSuave),
            ),
          ],
        ),
      ),
    );
  }
}
