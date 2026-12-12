import 'package:flutter/material.dart';

abstract final class Cores {
  static const fundo = Color(0xFFF4F7F2);
  static const tinta = Color(0xFF14291F);
  static const tintaSuave = Color(0xFF52655B);
  static const verde = Color(0xFF0B6E4F);
  static const verdeEscuro = Color(0xFF084F39);
  static const caminho = Color(0xFF7DBFA3);
  static const trofeu = Color(0xFFF2B632);
  static const trofeuEscuro = Color(0xFFC88A0A);
  static const bloqueado = Color(0xFFDCE3DC);
  static const bloqueadoEscuro = Color(0xFFC3CDC4);
}

ThemeData criarTema() {
  final esquema = ColorScheme.fromSeed(seedColor: Cores.verde).copyWith(
    primary: Cores.verde,
    surface: Cores.fundo,
    onSurface: Cores.tinta,
  );

  return ThemeData(
    colorScheme: esquema,
    scaffoldBackgroundColor: Cores.fundo,
    appBarTheme: const AppBarTheme(
      backgroundColor: Cores.fundo,
      foregroundColor: Cores.tinta,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        foregroundColor: Cores.verde,
        side: const BorderSide(color: Cores.verde, width: 1.5),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
}
