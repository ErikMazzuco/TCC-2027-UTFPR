import 'package:drift/drift.dart';

import '../dominio/modulo.dart';
import 'banco/banco.dart';

/// Lições concluídas por cada conta.
class ProgressoRepositorio {
  ProgressoRepositorio(this._banco);

  final Banco _banco;

  /// Concluir de novo não muda nada: vale a primeira vez.
  Future<void> concluir(int contaId, Licao licao) {
    return _banco
        .into(_banco.licoesConcluidas)
        .insert(
          LicoesConcluidasCompanion.insert(usuarioId: contaId, licao: licao.id),
          mode: InsertMode.insertOrIgnore,
        );
  }

  /// Identificadores das lições que a conta já concluiu.
  Future<Set<String>> concluidas(int contaId) async {
    final consulta = _banco.select(_banco.licoesConcluidas)
      ..where((l) => l.usuarioId.equals(contaId));
    return {for (final linha in await consulta.get()) linha.licao};
  }
}
