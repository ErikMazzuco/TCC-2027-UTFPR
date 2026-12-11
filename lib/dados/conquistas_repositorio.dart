import 'package:drift/drift.dart';

import '../dominio/conquista.dart';
import 'banco/banco.dart';

class ConquistasRepositorio {
  ConquistasRepositorio(this._banco);

  final Banco _banco;

  /// Devolve verdadeiro só na primeira vez, para a tela poder comemorar.
  Future<bool> conceder(int contaId, Conquista conquista) async {
    final nova = await _banco
        .into(_banco.conquistasObtidas)
        .insertReturningOrNull(
          ConquistasObtidasCompanion.insert(
            usuarioId: contaId,
            conquista: conquista,
          ),
          mode: InsertMode.insertOrIgnore,
        );
    return nova != null;
  }

  /// Troféus da conta, com a data em que cada um foi ganho.
  Future<Map<Conquista, DateTime>> obtidas(int contaId) async {
    final consulta = _banco.select(_banco.conquistasObtidas)
      ..where((c) => c.usuarioId.equals(contaId));
    return {
      for (final linha in await consulta.get()) linha.conquista: linha.obtidaEm,
    };
  }
}
