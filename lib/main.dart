import 'package:flutter/material.dart';

import 'app.dart';
import 'dados/banco/banco.dart';
import 'dados/contas_repositorio.dart';

void main() {
  runApp(App(contas: ContasRepositorio(Banco())));
}
