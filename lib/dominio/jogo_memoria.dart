import 'dart:math';

import 'desafio.dart';

/// Desafio "Jogo da memória" (#59, objetivo específico 3 do TCC): cada par
/// junta um conceito e a sua descrição, então achar o par exige ligar os dois,
/// e não só lembrar de figuras iguais.
///
/// Errar faz parte de um jogo da memória. Por isso só indica revisão quem
/// junta cartas que já conhecia. Não há cronômetro nem vidas (Seção 2.1.4 do
/// TCC).
class DesafioMemoria extends Desafio {
  const DesafioMemoria({
    required super.id,
    required super.titulo,
    required super.objetivo,
    required super.fonte,
    required super.conquista,
    required this.fases,
  });

  final List<FaseMemoria> fases;

  int get totalPares => fases.fold(0, (soma, fase) => soma + fase.pares.length);
}

/// Uma mesa de cartas do jogo.
class FaseMemoria {
  const FaseMemoria({required this.titulo, required this.pares});

  final String titulo;
  final List<ParMemoria> pares;
}

class ParMemoria {
  const ParMemoria({
    required this.conceito,
    required this.descricao,
    required this.explicacao,
    required this.licaoId,
  });

  /// Texto de uma das cartas.
  final String conceito;

  /// Texto da outra carta.
  final String descricao;

  /// Mostrada quando o par é achado.
  final String explicacao;

  /// Lição que ensina o conceito, para indicar revisão.
  final String licaoId;
}

class CartaMemoria {
  const CartaMemoria({
    required this.par,
    required this.ehConceito,
    required this.texto,
  });

  /// Índice do par na fase: duas cartas combinam quando ele é igual.
  final int par;
  final bool ehConceito;
  final String texto;
}

/// O que aconteceu ao tocar numa carta.
enum Virada { nada, abriu, achouPar, naoCombina, desvirou }

/// Estado de uma partida. Não depende de tela: a interface desenha o que está
/// aqui e chama [virar] e [avancar].
class PartidaMemoria {
  PartidaMemoria(this.desafio, {Random? sorteio})
    : _sorteio = sorteio ?? Random() {
    _montarFase();
  }

  final DesafioMemoria desafio;
  final Random _sorteio;

  int _fase = 0;
  late List<CartaMemoria> _cartas;
  final _abertas = <int>[];
  final _vistas = <int>{};
  final _achados = <int>{};
  int? _ultimoPar;
  int _erros = 0;
  final _licoesParaRevisar = <String>{};

  int get indiceFase => _fase;
  FaseMemoria get fase => desafio.fases[_fase];
  bool get ultimaFase => _fase == desafio.fases.length - 1;

  /// Cartas da fase, embaralhadas.
  List<CartaMemoria> get cartas => List.unmodifiable(_cartas);

  /// Pares (índices da fase) já achados.
  Set<int> get achados => Set.unmodifiable(_achados);
  int get paresAchados =>
      desafio.fases.take(_fase).fold(0, (soma, f) => soma + f.pares.length) +
      _achados.length;

  /// Tentativas que não formaram par, na partida inteira.
  int get erros => _erros;

  /// Lições de quem juntou um conceito com a descrição errada já conhecendo
  /// as duas cartas.
  Set<String> get licoesParaRevisar => Set.unmodifiable(_licoesParaRevisar);

  bool get faseConcluida => _achados.length == fase.pares.length;
  bool get concluida => ultimaFase && faseConcluida;

  /// Há duas cartas abertas que não formam par, à espera de desvirar.
  bool get naoCombinou => _abertas.length == 2;

  bool achada(int posicao) => _achados.contains(_cartas[posicao].par);
  bool aberta(int posicao) => _abertas.contains(posicao) || achada(posicao);

  /// Último par achado, até a próxima carta ser virada.
  ParMemoria? get ultimoPar =>
      _ultimoPar == null ? null : fase.pares[_ultimoPar!];

  /// Por que as duas cartas abertas não combinam, sem entregar o par certo.
  String? get feedbackDoErro {
    if (!naoCombinou) return null;
    final [a, b] = [for (final i in _abertas) _cartas[i]];
    if (a.ehConceito && b.ehConceito) {
      return 'São dois conceitos. Cada par junta um conceito e a sua '
          'descrição.';
    }
    if (!a.ehConceito && !b.ehConceito) {
      return 'São duas descrições. Cada par junta um conceito e a sua '
          'descrição.';
    }
    final conceito = a.ehConceito ? a : b;
    return 'Essa descrição não é de "${conceito.texto}". Guarde onde estão as '
        'duas cartas.';
  }

  /// Vira a carta. Com duas cartas erradas abertas, elas desviram primeiro:
  /// não há tempo contado para lê-las.
  Virada virar(int posicao) {
    if (naoCombinou) {
      final eraUmaDelas = _abertas.contains(posicao);
      _abertas.clear();
      if (eraUmaDelas) return Virada.desvirou;
    }
    if (aberta(posicao)) return Virada.nada;

    _ultimoPar = null;
    final conhecida = !_vistas.add(posicao);
    _abertas.add(posicao);
    if (_abertas.length == 1) return Virada.abriu;

    final [a, b] = [for (final i in _abertas) _cartas[i]];
    if (a.par == b.par) {
      _achados.add(a.par);
      _ultimoPar = a.par;
      _abertas.clear();
      return Virada.achouPar;
    }
    _erros++;
    if (conhecida && a.ehConceito != b.ehConceito) {
      final conceito = a.ehConceito ? a : b;
      _licoesParaRevisar.add(fase.pares[conceito.par].licaoId);
    }
    return Virada.naoCombina;
  }

  /// Passa para a próxima fase. Só vale com a fase atual concluída.
  void avancar() {
    if (!faseConcluida || ultimaFase) {
      throw StateError('A fase ainda não acabou ou já é a última.');
    }
    _fase++;
    _montarFase();
  }

  void _montarFase() {
    _abertas.clear();
    _vistas.clear();
    _achados.clear();
    _ultimoPar = null;
    _cartas = [
      for (final (i, par) in fase.pares.indexed) ...[
        CartaMemoria(par: i, ehConceito: true, texto: par.conceito),
        CartaMemoria(par: i, ehConceito: false, texto: par.descricao),
      ],
    ]..shuffle(_sorteio);
  }
}
