import 'package:flutter/material.dart';

import 'interface/login/tela_login.dart';
import 'interface/tema.dart';

/// Nome provisório do aplicativo. Trocar aqui muda em todas as telas.
const nomeDoApp = 'FitTrilha';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: nomeDoApp,
      debugShowCheckedModeBanner: false,
      theme: criarTema(),
      home: const TelaLogin(),
    );
  }
}
