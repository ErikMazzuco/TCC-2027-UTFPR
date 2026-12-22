import 'dart:math';

import 'conquista.dart';

/// Jogo de aplicação de um módulo, entre as lições e o quiz. Cada tipo de jogo
/// é uma subclasse, com a sua própria partida e a sua própria tela.
abstract class Desafio {
  const Desafio({
    required this.id,
    required this.titulo,
    required this.objetivo,
    required this.fonte,
    required this.conquista,
  });

  /// Gravado como etapa concluída da trilha: não mude os que já existem.
  final String id;
  final String titulo;

  /// Verbo + complemento (Anderson e Krathwohl, 2001).
  final String objetivo;
  final String fonte;

  /// Troféu de quem completa o jogo pela primeira vez.
  final Conquista conquista;
}

/// Desafio "Ligue os pares" (#25, objetivo específico 3 do TCC): a pessoa
/// aplica os conceitos do módulo a situações do dia a dia, ligando cada item
/// da coluna da esquerda ao conceito da direita.
///
/// O erro também ensina: um par errado mostra o que o conceito escolhido
/// significa, sem entregar a resposta (Hattie e Timperley, 2007). Não há
/// cronômetro nem vidas, para não punir quem ainda está aprendendo
/// (Seção 2.1.4 do TCC).
class DesafioPares extends Desafio {
  const DesafioPares({
    required super.id,
    required super.titulo,
    required super.objetivo,
    required super.fonte,
    required super.conquista,
    required this.fases,
  });

  final List<FaseDesafio> fases;

  int get totalPares =>
      fases.fold(0, (soma, fase) => soma + fase.conceitos.length);
}

/// Um tabuleiro do desafio, ligado a uma lição do módulo.
class FaseDesafio {
  const FaseDesafio({
    required this.titulo,
    required this.licaoId,
    required this.instrucao,
    required this.conceitos,
  });

  final String titulo;

  /// Lição que ensina estes conceitos, para indicar revisão.
  final String licaoId;
  final String instrucao;

  /// Cada conceito vira um par. Os nomes não se repetem dentro da fase, para
  /// cada item ter uma única resposta certa.
  final List<ConceitoDesafio> conceitos;
}

class ConceitoDesafio {
  const ConceitoDesafio({
    required this.nome,
    required this.explicacao,
    required this.exemplos,
  });

  /// Vai na coluna da direita.
  final String nome;

  /// Mostrada quando alguém liga a este conceito um item que não é dele.
  final String explicacao;

  /// Um deles é sorteado a cada partida para a coluna da esquerda. Nunca
  /// vazia (conferido nos testes do conteúdo).
  final List<String> exemplos;
}

/// O que aconteceu ao tocar num item.
sealed class Jogada {
  const Jogada();
}

/// Item marcado (ou desmarcado); falta escolher o outro lado.
class Selecionou extends Jogada {
  const Selecionou();
}

class Acertou extends Jogada {
  const Acertou({required this.faseConcluida});

  final bool faseConcluida;
}

class Errou extends Jogada {
  const Errou({required this.exemplo, required this.conceito});

  final String exemplo;
  final ConceitoDesafio conceito;

  /// Explica o conceito escolhido, sem dizer qual é o certo.
  String get feedback =>
      '"$exemplo" não combina com "${conceito.nome}". '
      '${conceito.explicacao}';
}

/// Item da coluna da esquerda numa partida.
class ItemPar {
  const ItemPar({required this.texto, required this.conceito});

  final String texto;

  /// Índice do conceito certo, na lista de conceitos da fase.
  final int conceito;
}

/// Estado de uma partida. Não depende de tela: a interface só desenha o que
/// está aqui e chama [tocarEsquerda] e [tocarDireita].
class PartidaPares {
  PartidaPares(this.desafio, {Random? sorteio})
    : _sorteio = sorteio ?? Random() {
    _montarFase();
  }

  final DesafioPares desafio;
  final Random _sorteio;

  int _fase = 0;
  late List<ItemPar> _esquerda;
  late List<int> _direita;
  final _ligados = <int>{};
  int? _escolhaEsquerda;
  int? _escolhaDireita;
  int _erros = 0;
  final _errosPorFase = <int>[];

  int get indiceFase => _fase;
  FaseDesafio get fase => desafio.fases[_fase];
  bool get ultimaFase => _fase == desafio.fases.length - 1;

  /// Itens da esquerda, embaralhados.
  List<ItemPar> get esquerda => List.unmodifiable(_esquerda);

  /// Índices dos conceitos da fase, na ordem em que aparecem à direita.
  List<int> get direita => List.unmodifiable(_direita);

  /// Conceitos (índices da fase) já ligados corretamente.
  Set<int> get ligados => Set.unmodifiable(_ligados);

  /// Posição escolhida em cada coluna, à espera do outro lado.
  int? get escolhaEsquerda => _escolhaEsquerda;
  int? get escolhaDireita => _escolhaDireita;

  /// Pares errados na partida inteira.
  int get erros => _erros;
  int get errosNaFase => _errosPorFase[_fase];

  /// Erros de cada fase já começada, para indicar o que revisar no fim.
  List<int> get errosPorFase => List.unmodifiable(_errosPorFase);

  bool get faseConcluida => _ligados.length == fase.conceitos.length;
  bool get concluida => ultimaFase && faseConcluida;

  Jogada tocarEsquerda(int posicao) {
    if (_ligados.contains(_esquerda[posicao].conceito)) {
      return const Selecionou();
    }
    _escolhaEsquerda = _escolhaEsquerda == posicao ? null : posicao;
    return _conferir();
  }

  Jogada tocarDireita(int posicao) {
    if (_ligados.contains(_direita[posicao])) return const Selecionou();
    _escolhaDireita = _escolhaDireita == posicao ? null : posicao;
    return _conferir();
  }

  /// Passa para a próxima fase. Só vale com a fase atual concluída.
  void avancar() {
    if (!faseConcluida || ultimaFase) {
      throw StateError('A fase ainda não acabou ou já é a última.');
    }
    _fase++;
    _montarFase();
  }

  Jogada _conferir() {
    final (e, d) = (_escolhaEsquerda, _escolhaDireita);
    if (e == null || d == null) return const Selecionou();
    _escolhaEsquerda = null;
    _escolhaDireita = null;

    final item = _esquerda[e];
    final conceito = _direita[d];
    if (item.conceito == conceito) {
      _ligados.add(conceito);
      return Acertou(faseConcluida: faseConcluida);
    }
    _erros++;
    _errosPorFase[_fase]++;
    return Errou(exemplo: item.texto, conceito: fase.conceitos[conceito]);
  }

  void _montarFase() {
    final conceitos = fase.conceitos;
    _ligados.clear();
    _escolhaEsquerda = null;
    _escolhaDireita = null;
    _errosPorFase.add(0);
    _esquerda = [
      for (final (i, conceito) in conceitos.indexed)
        ItemPar(
          texto: conceito.exemplos[_sorteio.nextInt(conceito.exemplos.length)],
          conceito: i,
        ),
    ]..shuffle(_sorteio);
    _direita = [for (var i = 0; i < conceitos.length; i++) i];
    // Embaralha a direita até nenhuma linha começar já casada, para o
    // tabuleiro não sugerir pares pela posição.
    for (var tentativa = 0; tentativa < 20; tentativa++) {
      _direita.shuffle(_sorteio);
      final casada = [
        for (var i = 0; i < conceitos.length; i++)
          _esquerda[i].conceito == _direita[i],
      ];
      if (!casada.contains(true)) break;
    }
  }
}
