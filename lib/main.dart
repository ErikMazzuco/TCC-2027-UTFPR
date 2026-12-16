import 'package:flutter/foundation.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'dados/banco/banco.dart';
import 'dados/conquistas_repositorio.dart';
import 'dados/contas_repositorio.dart';
import 'dados/nuvem/nuvem_supabase.dart';
import 'dados/progresso_repositorio.dart';
import 'dados/sincronizacao_repositorio.dart';

Future<void> main() async {
  // No iPhone, pelo navegador, o app não cria entradas no histórico (#50).
  // Com elas, arrastar da borda esquerda acionava o "voltar" do Safari ou do
  // Chrome, que mostrava uma imagem antiga da página (a abertura verde) até o
  // app se recuperar. Sem histórico, o gesto fica com o próprio app, que
  // volta uma tela como no iOS. Nos outros sistemas o botão "voltar" do
  // navegador continua voltando uma tela.
  if (kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    setUrlStrategy(null);
  }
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
