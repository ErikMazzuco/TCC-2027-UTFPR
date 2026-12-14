import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'dados/banco/banco.dart';
import 'dados/conquistas_repositorio.dart';
import 'dados/contas_repositorio.dart';
import 'dados/progresso_repositorio.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final banco = Banco();
  runApp(
    App(
      contas: ContasRepositorio(banco),
      conquistas: ConquistasRepositorio(banco),
      progresso: ProgressoRepositorio(banco),
      duracaoMinimaSplash: const Duration(milliseconds: 650),
    ),
  );
}
