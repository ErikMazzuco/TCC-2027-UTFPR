/// Tema escolhido no Perfil (#56). Fica salvo só neste aparelho.
enum PreferenciaTema {
  /// Segue o tema claro ou escuro do aparelho.
  automatico('Automático'),
  claro('Claro'),
  escuro('Escuro');

  const PreferenciaTema(this.rotulo);

  final String rotulo;
}
