/// Alternativa de uma pergunta de quiz.
class AlternativaQuiz {
  const AlternativaQuiz(this.texto, {this.feedback});

  final String texto;

  /// Feedback curto específico para esta alternativa, usado quando a pessoa
  /// a escolhe e erra, ajudando a corrigir o equívoco conceitual
  /// (Hattie e Timperley, 2007).
  final String? feedback;
}

/// Pergunta conceitual vinculada a uma lição do módulo.
class PerguntaQuiz {
  const PerguntaQuiz({
    required this.id,
    required this.licaoRelacionadaId,
    required this.enunciado,
    required this.alternativas,
    required this.indiceCorreta,
    required this.explicacao,
    required this.fonte,
  }) : assert(
         indiceCorreta >= 0,
         'indiceCorreta não pode ser negativo',
       );

  final String id;

  /// Identificador da lição revisada por esta pergunta.
  final String licaoRelacionadaId;
  final String enunciado;
  final List<AlternativaQuiz> alternativas;
  final int indiceCorreta;

  /// Explicação curta exibida imediatamente após a resposta.
  final String explicacao;
  final String fonte;

  bool acertou(int indiceEscolhido) => indiceEscolhido == indiceCorreta;

  /// Mensagem pedagógica adequada à escolha feita pela pessoa.
  String feedbackPara(int indiceEscolhido) {
    if (acertou(indiceEscolhido)) return explicacao;
    final especifico = alternativas[indiceEscolhido].feedback;
    if (especifico == null || especifico.isEmpty) return explicacao;
    return '$especifico $explicacao';
  }
}

/// Quiz de verificação de compreensão ao final de um módulo (Seção 2.3 do TCC).
class QuizModulo {
  const QuizModulo({
    required this.id,
    required this.titulo,
    required this.objetivo,
    required this.minimoAcertos,
    required this.perguntas,
  });

  /// Gravado no banco quando o quiz é respondido: não mude os que já existem.
  final String id;
  final String titulo;

  /// Escrito com verbo + complemento (Anderson e Krathwohl, 2001).
  final String objetivo;

  /// Critério de progressão definido na modelagem da trilha (Seção 2.3).
  final int minimoAcertos;
  final List<PerguntaQuiz> perguntas;

  int get totalPerguntas => perguntas.length;

  bool aprovado(int acertos) => acertos >= minimoAcertos;
}

/// Desempenho consolidado de uma conta em um quiz, persistido sem duplicações.
class ResultadoQuiz {
  const ResultadoQuiz({
    required this.quizId,
    required this.melhorAcertos,
    required this.totalPerguntas,
    required this.tentativas,
    required this.aprovado,
    required this.atualizadoEm,
  });

  final String quizId;
  final int melhorAcertos;
  final int totalPerguntas;
  final int tentativas;
  final bool aprovado;
  final DateTime atualizadoEm;

  bool get gabaritou => totalPerguntas > 0 && melhorAcertos == totalPerguntas;
}
