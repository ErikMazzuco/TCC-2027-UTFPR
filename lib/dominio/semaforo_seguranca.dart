import 'dart:math';

import 'desafio.dart';

/// Desafio "Semáforo da segurança" (#60, objetivo específico 3 do TCC): a
/// pessoa lê uma situação e decide se dá para seguir, se falta ajustar algo ou
/// se é hora de parar.
///
/// As três luzes valem para qualquer situação real: o que se pratica é a
/// decisão, e não a lembrança de uma resposta. Não há cronômetro nem vidas
/// (Seção 2.1.4 do TCC).
class DesafioSemaforo extends Desafio {
  const DesafioSemaforo({
    required super.id,
    required super.titulo,
    required super.objetivo,
    required super.fonte,
    required super.conquista,
    required this.fases,
  });

  final List<FaseSemaforo> fases;
}

/// Luz do semáforo, de cima para baixo.
enum Sinal {
  pare('Pare e busque ajuda', 'O corpo avisa que algo está errado'),
  ajuste('Ajuste antes de seguir', 'Falta um cuidado que dá para corrigir'),
  siga('Pode seguir', 'Os cuidados estão certos');

  const Sinal(this.rotulo, this.quando);

  final String rotulo;

  /// Quando esta luz é a certa.
  final String quando;
}

/// Onde acontecem as situações de uma fase.
enum Cenario {
  rua('Na rua'),
  academia('Na academia'),
  jogo('No jogo com os amigos');

  const Cenario(this.titulo);

  final String titulo;
}

class FaseSemaforo {
  const FaseSemaforo({
    required this.cenario,
    required this.situacoes,
    this.situacoesPorPartida = 4,
  });

  final Cenario cenario;

  /// Com pelo menos uma situação de cada [Sinal] (conferido nos testes do
  /// conteúdo).
  final List<SituacaoSeguranca> situacoes;

  /// Quantas são sorteadas a cada partida.
  final int situacoesPorPartida;
}

class SituacaoSeguranca {
  const SituacaoSeguranca({
    required this.texto,
    required this.sinal,
    required this.dica,
    required this.explicacao,
    required this.licaoId,
  });

  final String texto;

  /// Luz certa para a situação.
  final Sinal sinal;

  /// Aponta o que observar, sem dizer qual é a luz certa.
  final String dica;

  /// Mostrada quando a luz certa acende.
  final String explicacao;

  /// Lição que ensina este cuidado, para indicar revisão.
  final String licaoId;
}

/// Estado de uma partida. Não depende de tela: a interface desenha o que está
/// aqui e chama [escolher] e [avancar].
class PartidaSemaforo {
  PartidaSemaforo(this.desafio, {Random? sorteio}) {
    final aleatorio = sorteio ?? Random();
    _situacoes = [
      for (final (i, fase) in desafio.fases.indexed)
        for (final situacao in _sortear(fase, aleatorio))
          (fase: i, situacao: situacao),
    ];
  }

  final DesafioSemaforo desafio;
  late final List<({int fase, SituacaoSeguranca situacao})> _situacoes;

  int _indice = 0;
  bool _respondida = false;
  int _erros = 0;
  final _apagadas = <Sinal>{};
  final _licoesParaRevisar = <String>{};

  int get total => _situacoes.length;
  int get indiceFase => _situacoes[_indice].fase;
  FaseSemaforo get fase => desafio.fases[indiceFase];
  SituacaoSeguranca get situacao => _situacoes[_indice].situacao;

  /// Verdadeiro depois do acerto, até passar para a próxima.
  bool get respondida => _respondida;
  int get respondidas => _indice + (_respondida ? 1 : 0);
  bool get ultimaSituacao => _indice == total - 1;
  bool get concluida => ultimaSituacao && _respondida;

  /// Luzes erradas escolhidas na partida inteira.
  int get erros => _erros;

  /// Luzes já tentadas por engano nesta situação: ficam apagadas.
  Set<Sinal> get apagadas => Set.unmodifiable(_apagadas);

  /// Lições das situações que tiveram erro, sem repetir.
  Set<String> get licoesParaRevisar => Set.unmodifiable(_licoesParaRevisar);

  /// Para que serve a última luz tentada e o que observar na situação, sem
  /// dizer qual é a luz certa.
  String? get feedbackDoErro {
    if (_respondida || _apagadas.isEmpty) return null;
    final quando = _apagadas.last.quando;
    return 'Essa luz é para quando ${quando[0].toLowerCase()}'
        '${quando.substring(1)}. ${situacao.dica}';
  }

  /// Devolve se acertou. Depois do acerto, novas escolhas não contam.
  bool escolher(Sinal sinal) {
    if (_respondida) return true;
    if (sinal == situacao.sinal) {
      _respondida = true;
      return true;
    }
    if (_apagadas.add(sinal)) {
      _erros++;
      _licoesParaRevisar.add(situacao.licaoId);
    }
    return false;
  }

  void avancar() {
    if (!_respondida || ultimaSituacao) {
      throw StateError('A situação ainda está aberta ou já é a última.');
    }
    _indice++;
    _respondida = false;
    _apagadas.clear();
  }

  /// Uma situação de cada luz e o resto ao acaso: as três respostas aparecem
  /// em toda fase, numa ordem que não entrega a próxima.
  static List<SituacaoSeguranca> _sortear(FaseSemaforo fase, Random aleatorio) {
    final embaralhadas = [...fase.situacoes]..shuffle(aleatorio);
    final umaDeCada = [
      for (final sinal in Sinal.values)
        embaralhadas.firstWhere((situacao) => situacao.sinal == sinal),
    ];
    final resto = embaralhadas
        .where((situacao) => !umaDeCada.contains(situacao))
        .take(fase.situacoesPorPartida - umaDeCada.length);
    return [...umaDeCada, ...resto]..shuffle(aleatorio);
  }
}
