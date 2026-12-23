import 'dart:js_interop';

@JS('history.replaceState')
external void _trocarEndereco(JSAny? estado, String titulo, String endereco);

/// Tira da barra de endereço o que veio da página do Google (#61). Sem isso,
/// recarregar a página depois de uma desistência mostraria o erro de novo.
void limparEndereco() =>
    _trocarEndereco(null, '', Uri.base.resolve('.').toString());
