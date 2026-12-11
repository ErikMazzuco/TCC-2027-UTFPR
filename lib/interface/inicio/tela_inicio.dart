import 'package:flutter/material.dart';

import '../../app.dart';
import '../../dados/conquistas_repositorio.dart';
import '../../dados/contas_repositorio.dart';
import '../../dados/trilha_inicial.dart';
import '../../dominio/conquista.dart';
import '../../dominio/conta.dart';
import '../../dominio/modulo.dart';
import '../perfil/avatar.dart';
import '../perfil/tela_perfil.dart';
import '../tema.dart';
import 'item_trilha.dart';

class TelaInicio extends StatelessWidget {
  const TelaInicio({
    super.key,
    required this.conta,
    required this.contas,
    required this.conquistas,
    required this.aoAlterarConta,
    required this.aoSair,
  });

  final Conta conta;
  final ContasRepositorio contas;
  final ConquistasRepositorio conquistas;
  final ValueChanged<Conta> aoAlterarConta;
  final VoidCallback aoSair;

  void _abrirPerfil(BuildContext context, {AbaPerfil aba = AbaPerfil.sobre}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TelaPerfil(
          conta: conta,
          contas: contas,
          conquistas: conquistas,
          abaInicial: aba,
          aoAlterarConta: aoAlterarConta,
          aoSair: aoSair,
        ),
      ),
    );
  }

  Future<void> _abrirModulo(BuildContext context, Modulo modulo) async {
    final conceder = modulo.numero == 1
        ? conquistas.conceder(conta.id, Conquista.pontoDePartida)
        : Future.value(false);
    // O aviso espera o painel fechar, senão ficaria escondido atrás dele.
    final (nova, _) = await (
      conceder,
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => _DetalhesModulo(modulo: modulo),
      ),
    ).wait;
    if (!nova || !context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Troféu conquistado: ${Conquista.pontoDePartida.titulo}'),
        duration: const Duration(seconds: 6),
        // Com um botão, o aviso ficaria na tela para sempre por padrão.
        persist: false,
        action: SnackBarAction(
          label: 'Ver',
          onPressed: () => _abrirPerfil(context, aba: AbaPerfil.trofeus),
        ),
      ),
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
          IconButton(
            tooltip: 'Perfil',
            onPressed: () => _abrirPerfil(context),
            icon: AvatarConta(nome: conta.nome, foto: conta.foto, raio: 20),
          ),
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
