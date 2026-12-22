import 'dart:math';

import 'desafio.dart';

/// Lado do boneco no desafio "Mapa do corpo" (#57).
enum VistaCorpo {
  frente('De frente'),
  costas('De costas');

  const VistaCorpo(this.rotulo);

  final String rotulo;
}

/// Regiões do boneco que podem ser tocadas, com os lados em que aparecem.
enum Musculo {
  deltoide({VistaCorpo.frente, VistaCorpo.costas}),
  peitoral({VistaCorpo.frente}),
  biceps({VistaCorpo.frente}),
  triceps({VistaCorpo.costas}),
  retoDoAbdome({VistaCorpo.frente}),
  eretorDaEspinha({VistaCorpo.costas}),
  gluteoMaximo({VistaCorpo.costas}),
  quadriceps({VistaCorpo.frente}),
  isquiotibiais({VistaCorpo.costas}),
  panturrilha({VistaCorpo.costas});

  const Musculo(this.vistas);

  final Set<VistaCorpo> vistas;
}

/// Desafio "Mapa do corpo" (#57, objetivo específico 3 do TCC): a pessoa toca
/// no boneco o músculo que a pergunta descreve.
///
/// Como no "Ligue os pares", o erro também ensina e não há cronômetro nem
/// vidas (Seção 2.1.4 do TCC).
class DesafioMapa extends Desafio {
  const DesafioMapa({
    required super.id,
    required super.titulo,
    required super.objetivo,
    required super.fonte,
    required super.conquista,
    required this.musculos,
    required this.fases,
  });

  /// O que o boneco sabe dizer de cada região (conferido nos testes: todas).
  final Map<Musculo, FichaMusculo> musculos;
  final List<FaseMapa> fases;

  int get totalPerguntas =>
      fases.fold(0, (soma, fase) => soma + fase.perguntasPorPartida);
}

class FichaMusculo {
  const FichaMusculo({
    required this.nome,
    required this.lugar,
    required this.explicacao,
    required this.licaoId,
  });

  final String nome;

  /// Onde fica, sem dizer o nome: serve de dica e de opção na lista.
  final String lugar;

  /// O que faz. Aparece ao acertar e ao tocar nele por engano.
  final String explicacao;

  /// Lição que ensina este músculo, para indicar revisão.
  final String licaoId;
}

class FaseMapa {
  const FaseMapa({
    required this.titulo,
    required this.perguntas,
    this.perguntasPorPartida = 4,
  });

  final String titulo;

  /// Um músculo aparece no máximo uma vez por fase.
  final List<PerguntaMapa> perguntas;

  /// Quantas são sorteadas a cada partida.
  final int perguntasPorPartida;
}

class PerguntaMapa {
  const PerguntaMapa(this.musculo, this.enunciado);

  final Musculo musculo;
  final String enunciado;
}

/// Estado de uma partida. Não depende de tela: a interface desenha o que está
/// aqui e chama [tocar] e [avancar].
class PartidaMapa {
  PartidaMapa(this.desafio, {Random? sorteio}) {
    final aleatorio = sorteio ?? Random();
    _perguntas = [
      for (final (i, fase) in desafio.fases.indexed)
        for (final pergunta in ([
          ...fase.perguntas,
        ]..shuffle(aleatorio)).take(fase.perguntasPorPartida))
          (fase: i, pergunta: pergunta),
    ];
  }

  /// Erros numa pergunta até a dica aparecer.
  static const errosParaDica = 2;

  final DesafioMapa desafio;
  late final List<({int fase, PerguntaMapa pergunta})> _perguntas;

  int _indice = 0;
  bool _respondida = false;
  int _erros = 0;
  int _errosNaPergunta = 0;
  Musculo? _ultimoErrado;
  final _musculosComErro = <Musculo>{};

  int get indice => _indice;
  int get total => _perguntas.length;
  int get indiceFase => _perguntas[_indice].fase;
  FaseMapa get fase => desafio.fases[indiceFase];
  PerguntaMapa get pergunta => _perguntas[_indice].pergunta;
  FichaMusculo get resposta => desafio.musculos[pergunta.musculo]!;

  /// Verdadeiro depois do acerto, até passar para a próxima.
  bool get respondida => _respondida;
  int get respondidas => _indice + (_respondida ? 1 : 0);
  bool get ultimaPergunta => _indice == total - 1;
  bool get concluida => ultimaPergunta && _respondida;

  /// Toques errados na partida inteira.
  int get erros => _erros;

  /// Último músculo tocado por engano nesta pergunta.
  Musculo? get ultimoErrado => _ultimoErrado;

  /// Diz o que é o músculo tocado, sem entregar a resposta.
  String? get feedbackDoErro {
    final ficha = desafio.musculos[_ultimoErrado];
    if (ficha == null) return null;
    return 'Você tocou em: ${ficha.nome}. ${ficha.explicacao}';
  }

  /// Lugar da resposta, para quem já errou [errosParaDica] vezes.
  String? get dica => !_respondida && _errosNaPergunta >= errosParaDica
      ? 'Procure aqui: ${resposta.lugar.toLowerCase()}.'
      : null;

  /// Lições dos músculos perguntados que tiveram erro, sem repetir.
  Set<String> get licoesParaRevisar => {
    for (final musculo in _musculosComErro) desafio.musculos[musculo]!.licaoId,
  };

  /// Devolve se acertou. Depois do acerto, novos toques não contam.
  bool tocar(Musculo musculo) {
    if (_respondida) return true;
    if (musculo == pergunta.musculo) {
      _respondida = true;
      _ultimoErrado = null;
      return true;
    }
    _erros++;
    _errosNaPergunta++;
    _ultimoErrado = musculo;
    _musculosComErro.add(pergunta.musculo);
    return false;
  }

  void avancar() {
    if (!_respondida || ultimaPergunta) {
      throw StateError('A pergunta ainda está aberta ou já é a última.');
    }
    _indice++;
    _respondida = false;
    _errosNaPergunta = 0;
    _ultimoErrado = null;
  }
}
