import 'package:material_ui/material_ui.dart';

import '../dominio/preferencia_tema.dart';

/// Leva o tema escolhido e a forma de trocá-lo para qualquer tela (#56).
/// Fica acima do [MaterialApp], em `app.dart`.
class ControleDeTema extends InheritedWidget {
  const ControleDeTema({
    super.key,
    required this.atual,
    required this.aoEscolher,
    required super.child,
  });

  final PreferenciaTema atual;
  final ValueChanged<PreferenciaTema> aoEscolher;

  /// Nulo nos testes que montam uma tela sem o app inteiro.
  static ControleDeTema? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ControleDeTema>();

  @override
  bool updateShouldNotify(ControleDeTema antigo) => antigo.atual != atual;
}

ThemeMode modoDoTema(PreferenciaTema preferencia) => switch (preferencia) {
  PreferenciaTema.automatico => ThemeMode.system,
  PreferenciaTema.claro => ThemeMode.light,
  PreferenciaTema.escuro => ThemeMode.dark,
};
