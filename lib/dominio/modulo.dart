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
  });

  final int numero;
  final String titulo;

  /// Escrito com verbo + complemento (Anderson e Krathwohl, 2001).
  final String objetivo;
  final StatusModulo status;

  /// Na ordem em que são liberadas.
  final List<Licao> licoes;

  bool get disponivel => status == StatusModulo.disponivel;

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
}

enum SituacaoLicao { concluida, atual, bloqueada }

class Licao {
  const Licao({
    required this.id,
    required this.titulo,
    required this.paginas,
    required this.fonte,
  });

  /// Gravado no banco quando a lição é concluída: não mude os que já existem.
  final String id;
  final String titulo;
  final List<PaginaLicao> paginas;
  final String fonte;
}

class PaginaLicao {
  const PaginaLicao(this.titulo, this.texto);

  final String titulo;
  final String texto;
}
