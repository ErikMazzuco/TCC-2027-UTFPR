import 'package:material_ui/material_ui.dart';

import '../../dominio/mapa_corpo.dart';
import '../tema.dart';
import 'casca_desafio.dart';
import 'desenho_corpo.dart';
import 'pecas_desafio.dart';

/// Desafio "Mapa do corpo" (#57): a pergunta em cima, o boneco de frente e de
/// costas no meio e o retorno embaixo, sempre à vista.
class TelaMapaCorpo extends TelaDesafio<DesafioMapa> {
  const TelaMapaCorpo({
    super.key,
    required super.modulo,
    required super.desafio,
    required super.aoConcluir,
    super.sorteio,
  });

  @override
  State<TelaMapaCorpo> createState() => _TelaMapaCorpoState();
}

class _TelaMapaCorpoState extends EstadoDesafio<TelaMapaCorpo> {
  late PartidaMapa _partida;
  bool _listaAberta = false;

  @override
  void novaPartida() =>
      _partida = PartidaMapa(widget.desafio, sorteio: widget.sorteio);

  @override
  bool get comecou => _partida.respondidas > 0;

  @override
  int get erros => _partida.erros;

  @override
  String get resumo =>
      resumoComErros('Você achou os ${_partida.total} músculos', erros);

  @override
  String get elogioSemErros =>
      'Você já sabe onde ficam os grupos musculares e o que cada um faz.';

  @override
  Iterable<String> get licoesParaRevisar => _partida.licoesParaRevisar;

  @override
  Widget construirJogo(BuildContext context) {
    final partida = _partida;
    final ficha = partida.resposta;
    final erro = partida.feedbackDoErro;

    return JogoComRetorno(
      jogo: _pergunta,
      aviso: partida.respondida
          ? AvisoDesafio(
              acerto: true,
              titulo:
                  'Isso! ${ficha.nome[0].toUpperCase()}'
                  '${ficha.nome.substring(1)}',
              texto: '${ficha.lugar}. ${ficha.explicacao}',
            )
          : erro == null
          ? null
          : AvisoDesafio(
              acerto: false,
              titulo: 'Ainda não',
              texto: [erro, ?partida.dica].join(' '),
            ),
      botao: partida.respondida
          ? botaoAvancar(
              fim: partida.ultimaPergunta,
              rotulo: 'Próxima pergunta',
              avancar: partida.avancar,
            )
          : null,
    );
  }

  Widget _pergunta(BuildContext context, double altura) {
    final textos = Theme.of(context).textTheme;
    final partida = _partida;
    final certo = partida.respondida ? partida.pergunta.musculo : null;
    final leitorDeTela = MediaQuery.accessibleNavigationOf(context);
    final pelaLista = _listaAberta || leitorDeTela;

    return ListView(
      controller: rolagem,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        CabecalhoFase(
          indice: partida.indiceFase,
          fases: widget.desafio.fases.length,
          titulo: partida.fase.titulo,
          feitos: partida.respondidas,
          total: partida.total,
          unidade: 'perguntas',
        ),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          child: Text(
            partida.pergunta.enunciado,
            style: textos.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 12),
        if (pelaLista)
          _lista()
        else
          SizedBox(
            height: (altura * 0.58).clamp(260.0, 420.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final vista in VistaCorpo.values)
                  Flexible(
                    child: Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: BonecoCorpo(
                              key: ValueKey(vista),
                              vista: vista,
                              certo: certo,
                              errado: partida.ultimoErrado,
                              aoTocar: _tocar,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        ExcludeSemantics(
                          child: Text(
                            vista.rotulo,
                            style: textos.labelMedium?.copyWith(
                              color: context.cores.tintaSuave,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        if (!leitorDeTela)
          Center(
            child: TextButton.icon(
              onPressed: () => setState(() => _listaAberta = !_listaAberta),
              icon: Icon(pelaLista ? Icons.accessibility : Icons.list),
              label: Text(
                pelaLista ? 'Responder no boneco' : 'Responder pela lista',
              ),
            ),
          ),
      ],
    );
  }

  /// O mesmo jogo sem o boneco, para teclado e leitor de tela: escolhe-se
  /// pelo lugar do corpo, sem ler o nome do músculo.
  Widget _lista() => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final musculo in Musculo.values)
        ActionChip(
          label: Text(widget.desafio.musculos[musculo]!.lugar),
          onPressed: _partida.respondida ? null : () => _tocar(musculo),
        ),
    ],
  );

  void _tocar(Musculo musculo) {
    if (_partida.respondida) return;
    setState(() => _partida.tocar(musculo));
  }
}
