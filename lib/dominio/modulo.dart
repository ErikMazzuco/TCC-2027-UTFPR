import 'desafio.dart';
import 'quiz.dart';

/// Situação de um módulo dentro da trilha.
enum StatusModulo { disponivel, emBreve }

/// Um módulo trata de um tema delimitado e tem um objetivo de aprendizagem,
/// conforme a definição de trilha adotada no TCC (Seção 2.3).
class Modulo {
  const Modulo({
    required this.numero,
    required this.titulo,
    required this.objetivo,
    required this.status,
    this.licoes = const [],
    this.desafio,
    this.quiz,
  });

  final int numero;
  final String titulo;

  /// Escrito com verbo + complemento (Anderson e Krathwohl, 2001).
  final String objetivo;
  final StatusModulo status;

  /// Na ordem em que são liberadas.
  final List<Licao> licoes;

  /// Desafio de aplicação, entre as lições e o quiz (#25). Libera com as
  /// lições, como o quiz, mas não o bloqueia. Nulo quando não existe.
  final DesafioPares? desafio;

  /// Quiz de verificação ao final do módulo. Nulo quando ainda não existe.
  final QuizModulo? quiz;

  bool get disponivel => status == StatusModulo.disponivel;

  /// Quantas lições deste módulo já foram concluídas.
  int licoesFeitas(Set<String> concluidas) =>
      licoes.where((licao) => concluidas.contains(licao.id)).length;

  /// Fração concluída das lições (0.0 a 1.0), protegida contra módulo vazio.
  double progressoLicoes(Set<String> concluidas) =>
      licoes.isEmpty ? 0.0 : licoesFeitas(concluidas) / licoes.length;

  bool todasLicoesConcluidas(Set<String> concluidas) =>
      licoes.isNotEmpty && licoesFeitas(concluidas) == licoes.length;

  /// Primeira lição ainda não concluída, ou nulo se todas já foram.
  Licao? licaoAtual(Set<String> concluidas) {
    for (final licao in licoes) {
      if (!concluidas.contains(licao.id)) return licao;
    }
    return null;
  }

  /// Uma lição abre quando a anterior é concluída. As já concluídas continuam
  /// abertas para revisão.
  SituacaoLicao situacao(Licao licao, Set<String> concluidas) {
    if (concluidas.contains(licao.id)) return SituacaoLicao.concluida;
    return licaoAtual(concluidas) == licao
        ? SituacaoLicao.atual
        : SituacaoLicao.bloqueada;
  }

  /// Situação do quiz final do módulo.
  SituacaoLicao situacaoQuiz(Set<String> concluidas, ResultadoQuiz? resultado) {
    if (quiz == null) return SituacaoLicao.bloqueada;
    if (resultado?.aprovado ?? false) return SituacaoLicao.concluida;
    return todasLicoesConcluidas(concluidas)
        ? SituacaoLicao.atual
        : SituacaoLicao.bloqueada;
  }

  /// Situação do desafio: libera com as lições e fica concluído depois da
  /// primeira vez (pode ser jogado de novo para praticar).
  SituacaoLicao situacaoDesafio(Set<String> concluidas) {
    final desafio = this.desafio;
    if (desafio == null) return SituacaoLicao.bloqueada;
    if (concluidas.contains(desafio.id)) return SituacaoLicao.concluida;
    return todasLicoesConcluidas(concluidas)
        ? SituacaoLicao.atual
        : SituacaoLicao.bloqueada;
  }

  /// Busca uma lição pelo identificador, útil para sugerir revisão após erros.
  Licao? buscarLicao(String id) {
    for (final licao in licoes) {
      if (licao.id == id) return licao;
    }
    return null;
  }
}

enum SituacaoLicao { concluida, atual, bloqueada }

/// Regras que dependem da ordem dos módulos na trilha.
extension TrilhaDeModulos on List<Modulo> {
  /// Um módulo abre quando a pessoa é aprovada no quiz do módulo anterior
  /// (critério de desbloqueio da Seção 2.3 do TCC, #24). O primeiro já
  /// começa aberto, e um módulo "em breve" nunca abre.
  bool liberado(Modulo modulo, Map<String, ResultadoQuiz> resultados) {
    if (!modulo.disponivel) return false;
    final posicao = indexOf(modulo);
    if (posicao <= 0) return true;
    final quizAnterior = this[posicao - 1].quiz;
    return quizAnterior == null ||
        (resultados[quizAnterior.id]?.aprovado ?? false);
  }

  /// Módulo anterior, para explicar o que falta para abrir [modulo].
  Modulo? anteriorA(Modulo modulo) {
    final posicao = indexOf(modulo);
    return posicao > 0 ? this[posicao - 1] : null;
  }

  /// O módulo em que a pessoa está: o primeiro liberado com algo por fazer
  /// (lição, desafio ou quiz), ou o último liberado se tudo estiver feito.
  Modulo moduloDaVez(
    Set<String> concluidas,
    Map<String, ResultadoQuiz> resultados,
  ) {
    Modulo? ultimoLiberado;
    for (final modulo in this) {
      if (!liberado(modulo, resultados)) continue;
      ultimoLiberado = modulo;
      if (modulo.temPendencia(concluidas, resultados[modulo.quiz?.id])) {
        return modulo;
      }
    }
    return ultimoLiberado ?? first;
  }
}

extension on Modulo {
  /// Como no próximo passo do resumo: o desafio é opcional, então depois da
  /// aprovação no quiz o módulo não prende mais a pessoa.
  bool temPendencia(Set<String> concluidas, ResultadoQuiz? resultado) {
    if (licaoAtual(concluidas) != null) return true;
    if (quiz == null) {
      return desafio != null && !concluidas.contains(desafio!.id);
    }
    return !(resultado?.aprovado ?? false);
  }
}

class Licao {
  const Licao({
    required this.id,
    required this.titulo,
    required this.paginas,
    required this.fonte,
    this.objetivo,
    this.pontoChave,
  });

  /// Gravado no banco quando a lição é concluída: não mude os que já existem.
  final String id;
  final String titulo;
  final List<PaginaLicao> paginas;
  final String fonte;

  /// Objetivo de aprendizagem específico da lição (verbo + complemento).
  final String? objetivo;

  /// Síntese conceitual exibida ao final da lição para apoiar a retenção.
  final String? pontoChave;
}

class PaginaLicao {
  const PaginaLicao(this.titulo, this.texto);

  final String titulo;
  final String texto;
}
