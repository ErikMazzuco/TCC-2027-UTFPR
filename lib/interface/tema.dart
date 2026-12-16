import 'package:material_ui/material_ui.dart';

abstract final class Cores {
  static const fundo = Color(0xFFF4F7F2);
  static const cartao = Colors.white;
  static const bordaSuave = Color(0xFFD5DFD7);
  static const tinta = Color(0xFF14291F);
  static const tintaSuave = Color(0xFF4B5E54);
  static const verde = Color(0xFF0B6E4F);
  static const verdeEscuro = Color(0xFF084F39);
  static const verdeSuave = Color(0xFFE3F2EB);
  static const caminho = Color(0xFF7DBFA3);
  static const trofeu = Color(0xFFF2B632);
  static const trofeuEscuro = Color(0xFFC88A0A);
  static const trofeuSuave = Color(0xFFFFF5DC);
  static const revisaoFundo = Color(0xFFFFF1E6);
  static const revisaoTinta = Color(0xFF9A3E0A);
  static const bloqueado = Color(0xFFDCE3DC);
  static const bloqueadoEscuro = Color(0xFFC3CDC4);
}

/// Espaço que a barra de navegação flutuante (ou a área segura do sistema)
/// ocupa embaixo. Entra no espaço do fim das telas roladas, para o último item
/// não ficar escondido atrás da barra.
double margemDaBarra(BuildContext context) =>
    MediaQuery.paddingOf(context).bottom;

ThemeData criarTema() {
  final esquema = ColorScheme.fromSeed(seedColor: Cores.verde).copyWith(
    primary: Cores.verde,
    surface: Cores.fundo,
    onSurface: Cores.tinta,
  );

  return ThemeData(
    colorScheme: esquema,
    // Sem "foto" (snapshot) da tela durante a troca de páginas no Android:
    // em GPUs mais simples, como a PowerVR do Galaxy A03 Core, ela é a causa
    // provável do quadro todo verde ao voltar com o gesto. Custa um pouco de
    // desempenho na animação. Os outros sistemas seguem o padrão do Flutter.
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        ...const PageTransitionsTheme().builders,
        TargetPlatform.android: const PredictiveBackPageTransitionsBuilder(
          allowSnapshotting: false,
        ),
      },
    ),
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
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Cores.cartao,
      indicatorColor: Cores.verdeSuave,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (estados) => IconThemeData(
          color: estados.contains(WidgetState.selected)
              ? Cores.verde
              : Cores.tintaSuave,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (estados) => TextStyle(
          fontSize: 12,
          fontWeight: estados.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w600,
          color: estados.contains(WidgetState.selected)
              ? Cores.verde
              : Cores.tintaSuave,
        ),
      ),
    ),
  );
}
