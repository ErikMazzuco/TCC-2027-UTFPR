import 'dart:async';

/// Acompanha quem está voltando da página do Google (#61).
///
/// A biblioteca do Supabase recebe o endereço da volta e troca o código que
/// vem nele por uma sessão, mas avisa do mesmo jeito qualquer entrada. Aqui a
/// volta do Google é separada das outras, e o resultado fica guardado até a
/// tela buscar: ele pode chegar antes de ela existir.
class VoltaDoGoogle {
  /// Se a troca nunca responder, a abertura do app não fica presa.
  static const _limite = Duration(seconds: 20);

  final _avisos = StreamController<void>.broadcast();
  Completer<void>? _troca;

  /// Alguém voltou e o resultado ainda não foi entregue.
  bool get pendente => _pendente;
  bool _pendente = false;

  /// Um aviso por volta, quando ela começa. Quem passa a ouvir depois recebe o
  /// aviso da que ainda não foi entregue.
  Stream<void> get avisos async* {
    if (_pendente) yield null;
    yield* _avisos.stream;
  }

  /// Diz à biblioteca se o [endereco] recebido traz uma entrada: com o código
  /// da sessão ou com o motivo de não ter dado certo.
  bool reconhecer(Uri endereco) {
    final parametros = endereco.queryParameters;
    final volta =
        parametros.containsKey('code') || parametros.containsKey('error');
    if (volta) {
      // Sem ninguém esperando, uma falha não pode virar erro solto.
      _troca = Completer<void>()..future.ignore();
      _pendente = true;
      _avisos.add(null);
    }
    return volta;
  }

  /// A sessão foi aberta. Sem efeito quando a entrada não veio do Google.
  void deuCerto() => _terminar((troca) => troca.complete());

  void falhou(Object erro) => _terminar((troca) => troca.completeError(erro));

  /// Espera a troca do código e entrega a volta, uma vez só. Falso quando
  /// ninguém voltou; lança o erro da troca se ela falhou.
  Future<bool> receber() async {
    if (!_pendente) return false;
    _pendente = false;
    await _troca!.future.timeout(_limite);
    return true;
  }

  /// Esquece uma volta que ninguém buscou, para ela não aparecer depois.
  void descartar() => _pendente = false;

  void _terminar(void Function(Completer<void> troca) fim) {
    final troca = _troca;
    if (troca != null && !troca.isCompleted) fim(troca);
  }
}
