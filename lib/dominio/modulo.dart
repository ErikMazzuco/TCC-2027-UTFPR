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
    this.topicos = const [],
  });

  final int numero;
  final String titulo;

  /// Escrito com verbo + complemento (Anderson e Krathwohl, 2001).
  final String objetivo;
  final StatusModulo status;
  final List<String> topicos;

  bool get disponivel => status == StatusModulo.disponivel;
}
