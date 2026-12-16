import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'dados/banco/banco.dart';
import 'dados/conquistas_repositorio.dart';
import 'dados/contas_repositorio.dart';
import 'dados/nuvem/nuvem_supabase.dart';
import 'dados/progresso_repositorio.dart';
import 'dados/sincronizacao_repositorio.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final banco = Banco();
  // Sem a configuração no .env, a nuvem fica desligada e tudo funciona só no
  // aparelho.
  final nuvem = await abrirNuvem();
  runApp(
    App(
      contas: ContasRepositorio(banco, nuvem: nuvem),
      conquistas: ConquistasRepositorio(banco),
      progresso: ProgressoRepositorio(banco),
      sincronizacao: SincronizacaoRepositorio(banco, nuvem),
      duracaoMinimaSplash: const Duration(milliseconds: 650),
    ),
  );
}
