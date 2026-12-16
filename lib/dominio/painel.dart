import 'modulo.dart';
import 'nuvem.dart';
import 'progresso.dart';

/// Um aluno como o administrador o vê no painel (#48): só o necessário para
/// acompanhar o aprendizado, sem senha, foto nem redes sociais.
class AlunoPainel {
  const AlunoPainel({
    required this.idNuvem,
    required this.nome,
    required this.email,
    required this.criadoEm,
    required this.ultimoAcesso,
    required this.progresso,
  });

  final String idNuvem;
  final String nome;
  final String email;
  final DateTime criadoEm;

  /// Último login com internet. Nulo se nunca entrou depois de criar a conta.
  final DateTime? ultimoAcesso;
  final ProgressoNuvem progresso;

  /// Nível, pontos e lições com a mesma regra das telas do aluno.
  ResumoProgresso resumo(List<Modulo> trilha) => ResumoProgresso.calcular(
    trilha: trilha,
    licoesConcluidas: progresso.licoes.keys.toSet(),
    resultadosQuiz: progresso.quizzes,
    conquistas: progresso.conquistas,
  );

  /// Data mais recente em que algo aconteceu na conta.
  DateTime get ultimaAtividade => [
    criadoEm,
    ?ultimoAcesso,
    ...progresso.licoes.values,
    ...progresso.conquistas.values,
    for (final r in progresso.quizzes.values) r.atualizadoEm,
  ].reduce((a, b) => a.isAfter(b) ? a : b);

  bool combina(String busca) {
    final termo = busca.trim().toLowerCase();
    return termo.isEmpty ||
        nome.toLowerCase().contains(termo) ||
        email.toLowerCase().contains(termo);
  }
}

/// Visão geral da turma, para o topo do painel.
class ResumoTurma {
  const ResumoTurma({
    required this.alunos,
    required this.comecaram,
    required this.concluiramLicoes,
    required this.aprovadosNoQuiz,
  });

  factory ResumoTurma.calcular(List<AlunoPainel> alunos, List<Modulo> trilha) {
    final resumos = [for (final aluno in alunos) aluno.resumo(trilha)];
    return ResumoTurma(
      alunos: alunos.length,
      comecaram: resumos.where((r) => r.licoesConcluidas > 0).length,
      concluiramLicoes: resumos
          .where(
            (r) =>
                r.totalLicoesDisponiveis > 0 &&
                r.licoesConcluidas == r.totalLicoesDisponiveis,
          )
          .length,
      aprovadosNoQuiz: resumos.where((r) => r.quizzesAprovados > 0).length,
    );
  }

  final int alunos;

  /// Concluíram ao menos uma lição.
  final int comecaram;

  /// Concluíram todas as lições disponíveis.
  final int concluiramLicoes;
  final int aprovadosNoQuiz;
}
