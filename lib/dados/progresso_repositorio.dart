import 'dart:math';

import 'package:drift/drift.dart';

import '../dominio/desafio.dart';
import '../dominio/modulo.dart';
import '../dominio/quiz.dart';
import 'banco/banco.dart';

/// Lições concluídas e resultados de quizzes por conta.
class ProgressoRepositorio {
  ProgressoRepositorio(this._banco);

  final Banco _banco;

  /// Concluir de novo não muda nada: vale a primeira vez.
  Future<void> concluir(int contaId, Licao licao) =>
      _concluirEtapa(contaId, licao.id);

  /// O desafio é guardado como as lições: uma etapa concluída da trilha, com
  /// a data da primeira vez. Assim ele sincroniza com a conta online e
  /// aparece no painel sem tabela nova. Jogar de novo não muda nada.
  Future<void> concluirDesafio(int contaId, DesafioPares desafio) =>
      _concluirEtapa(contaId, desafio.id);

  Future<void> _concluirEtapa(int contaId, String etapa) {
    return _banco
        .into(_banco.licoesConcluidas)
        .insert(
          LicoesConcluidasCompanion.insert(usuarioId: contaId, licao: etapa),
          mode: InsertMode.insertOrIgnore,
        );
  }

  /// Identificadores das etapas (lições e desafios) que a conta já concluiu.
  Future<Set<String>> concluidas(int contaId) async {
    final consulta = _banco.select(_banco.licoesConcluidas)
      ..where((l) => l.usuarioId.equals(contaId));
    return {for (final linha in await consulta.get()) linha.licao};
  }

  /// Registra uma tentativa de quiz sem duplicar registros, preservando o
  /// melhor desempenho e a aprovação já conquistada.
  Future<ResultadoQuiz> registrarQuiz(
    int contaId, {
    required QuizModulo quiz,
    required int acertos,
  }) {
    final acertosValidos = acertos.clamp(0, quiz.totalPerguntas);
    return _banco.transaction(() async {
      final consulta = _banco.select(_banco.resultadosQuiz)
        ..where((r) => r.usuarioId.equals(contaId) & r.quiz.equals(quiz.id));
      final anterior = await consulta.getSingleOrNull();

      final melhor = max(anterior?.melhorAcertos ?? 0, acertosValidos);
      final tentativas = (anterior?.tentativas ?? 0) + 1;
      final aprovado =
          (anterior?.aprovado ?? false) || quiz.aprovado(acertosValidos);
      final agora = DateTime.now();

      await _banco
          .into(_banco.resultadosQuiz)
          .insertOnConflictUpdate(
            ResultadosQuizCompanion.insert(
              usuarioId: contaId,
              quiz: quiz.id,
              melhorAcertos: melhor,
              totalPerguntas: quiz.totalPerguntas,
              tentativas: tentativas,
              aprovado: aprovado,
              atualizadoEm: Value(agora),
            ),
          );

      return ResultadoQuiz(
        quizId: quiz.id,
        melhorAcertos: melhor,
        totalPerguntas: quiz.totalPerguntas,
        tentativas: tentativas,
        aprovado: aprovado,
        atualizadoEm: agora,
      );
    });
  }

  /// Resultados consolidados dos quizzes já respondidos pela conta.
  Future<Map<String, ResultadoQuiz>> resultadosQuiz(int contaId) async {
    final consulta = _banco.select(_banco.resultadosQuiz)
      ..where((r) => r.usuarioId.equals(contaId));
    return {
      for (final linha in await consulta.get())
        linha.quiz: ResultadoQuiz(
          quizId: linha.quiz,
          melhorAcertos: linha.melhorAcertos,
          totalPerguntas: linha.totalPerguntas,
          tentativas: linha.tentativas,
          aprovado: linha.aprovado,
          atualizadoEm: linha.atualizadoEm,
        ),
    };
  }
}
