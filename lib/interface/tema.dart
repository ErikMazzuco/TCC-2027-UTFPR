import 'package:material_ui/material_ui.dart';

/// Paleta do FitTrilha, com uma versão clara e uma escura (#56).
///
/// As telas leem as cores pelo tema ([CoresNoContexto.cores]), e não de
/// constantes fixas, para trocar de tema sem reiniciar o app.
///
/// Papéis:
/// - [verde], [sobreVerde]: preenchimentos da marca (cabeçalhos, botões,
///   paradas da trilha) e o que vai por cima deles. Iguais nos dois temas.
/// - [destaque]: verde de texto e ícone sobre fundo, cartão ou [verdeSuave].
///   No escuro é mais claro, para manter o contraste.
/// - [trofeu], [sobreTrofeu]: dourado dos troféus e o que vai por cima dele.
/// - [trofeuTexto]: dourado de texto e ícone sobre fundo ou [trofeuSuave].
/// - [semaforo], [sobreSemaforo], [luzPare], [luzAjuste], [luzSiga]: caixa e
///   luzes do desafio de segurança (#60). Como num semáforo de verdade, não
///   mudam de tema.
@immutable
class Cores extends ThemeExtension<Cores> {
  const Cores({
    required this.fundo,
    required this.cartao,
    required this.bordaSuave,
    required this.tinta,
    required this.tintaSuave,
    required this.destaque,
    required this.verdeEscuro,
    required this.verdeSuave,
    required this.caminho,
    required this.trofeuEscuro,
    required this.trofeuTexto,
    required this.trofeuSuave,
    required this.revisaoFundo,
    required this.revisaoTinta,
    required this.bloqueado,
    required this.bloqueadoEscuro,
  });

  static const verde = Color(0xFF0B6E4F);
  static const sobreVerde = Colors.white;
  static const trofeu = Color(0xFFF2B632);
  static const sobreTrofeu = Color(0xFF14291F);
  static const semaforo = Color(0xFF232E29);
  static const sobreSemaforo = Color(0xFFE6EFEA);
  static const luzPare = Color(0xFFE5484D);
  static const luzAjuste = trofeu;
  static const luzSiga = Color(0xFF3DBE82);

  static const claro = Cores(
    fundo: Color(0xFFF4F7F2),
    cartao: Colors.white,
    bordaSuave: Color(0xFFD5DFD7),
    tinta: Color(0xFF14291F),
    tintaSuave: Color(0xFF4B5E54),
    destaque: verde,
    verdeEscuro: Color(0xFF084F39),
    verdeSuave: Color(0xFFE3F2EB),
    caminho: Color(0xFF7DBFA3),
    trofeuEscuro: Color(0xFFC88A0A),
    trofeuTexto: Color(0xFFC88A0A),
    trofeuSuave: Color(0xFFFFF5DC),
    revisaoFundo: Color(0xFFFFF1E6),
    revisaoTinta: Color(0xFF9A3E0A),
    bloqueado: Color(0xFFDCE3DC),
    bloqueadoEscuro: Color(0xFFC3CDC4),
  );

  static const escuro = Cores(
    fundo: Color(0xFF0F1613),
    cartao: Color(0xFF18221D),
    bordaSuave: Color(0xFF2E3D35),
    tinta: Color(0xFFE6EFEA),
    tintaSuave: Color(0xFFA9BAB1),
    destaque: Color(0xFF6CCFA4),
    verdeEscuro: Color(0xFF063B2A),
    verdeSuave: Color(0xFF17332A),
    caminho: Color(0xFF3E8A6A),
    trofeuEscuro: Color(0xFFA87208),
    trofeuTexto: Color(0xFFF2C25A),
    trofeuSuave: Color(0xFF392D12),
    revisaoFundo: Color(0xFF3A2418),
    revisaoTinta: Color(0xFFF2A472),
    bloqueado: Color(0xFF2A332E),
    bloqueadoEscuro: Color(0xFF1C2420),
  );

  final Color fundo;
  final Color cartao;
  final Color bordaSuave;
  final Color tinta;
  final Color tintaSuave;
  final Color destaque;
  final Color verdeEscuro;
  final Color verdeSuave;
  final Color caminho;
  final Color trofeuEscuro;
  final Color trofeuTexto;
  final Color trofeuSuave;
  final Color revisaoFundo;
  final Color revisaoTinta;
  final Color bloqueado;
  final Color bloqueadoEscuro;

  @override
  Cores copyWith() => this;

  @override
  Cores lerp(Cores? outra, double t) {
    if (outra == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return Cores(
      fundo: c(fundo, outra.fundo),
      cartao: c(cartao, outra.cartao),
      bordaSuave: c(bordaSuave, outra.bordaSuave),
      tinta: c(tinta, outra.tinta),
      tintaSuave: c(tintaSuave, outra.tintaSuave),
      destaque: c(destaque, outra.destaque),
      verdeEscuro: c(verdeEscuro, outra.verdeEscuro),
      verdeSuave: c(verdeSuave, outra.verdeSuave),
      caminho: c(caminho, outra.caminho),
      trofeuEscuro: c(trofeuEscuro, outra.trofeuEscuro),
      trofeuTexto: c(trofeuTexto, outra.trofeuTexto),
      trofeuSuave: c(trofeuSuave, outra.trofeuSuave),
      revisaoFundo: c(revisaoFundo, outra.revisaoFundo),
      revisaoTinta: c(revisaoTinta, outra.revisaoTinta),
      bloqueado: c(bloqueado, outra.bloqueado),
      bloqueadoEscuro: c(bloqueadoEscuro, outra.bloqueadoEscuro),
    );
  }
}

extension CoresNoContexto on BuildContext {
  /// Paleta do tema atual. Reconstrói o widget quando o tema muda.
  Cores get cores => Theme.of(this).extension<Cores>() ?? Cores.claro;
}

/// Espaço que a barra de navegação flutuante (ou a área segura do sistema)
/// ocupa embaixo. Entra no espaço do fim das telas roladas, para o último item
/// não ficar escondido atrás da barra.
double margemDaBarra(BuildContext context) =>
    MediaQuery.paddingOf(context).bottom;

ThemeData criarTema({Brightness brilho = Brightness.light}) {
  final escuro = brilho == Brightness.dark;
  final cores = escuro ? Cores.escuro : Cores.claro;
  final esquema =
      ColorScheme.fromSeed(seedColor: Cores.verde, brightness: brilho).copyWith(
        // No escuro, o verde de destaque é mais claro e o texto dos botões
        // cheios fica escuro, para manter o contraste.
        primary: escuro ? cores.destaque : Cores.verde,
        onPrimary: escuro ? Cores.sobreTrofeu : Cores.sobreVerde,
        surface: cores.fundo,
        onSurface: cores.tinta,
        onSurfaceVariant: cores.tintaSuave,
        outlineVariant: cores.bordaSuave,
      );

  return ThemeData(
    brightness: brilho,
    colorScheme: esquema,
    extensions: [cores],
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
    scaffoldBackgroundColor: cores.fundo,
    appBarTheme: AppBarTheme(
      backgroundColor: cores.fundo,
      foregroundColor: cores.tinta,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: cores.cartao,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        // Botão cheio no verde da marca nos dois temas, como os cartões.
        backgroundColor: Cores.verde,
        foregroundColor: Cores.sobreVerde,
        minimumSize: const Size.fromHeight(54),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        foregroundColor: cores.destaque,
        side: BorderSide(color: cores.destaque, width: 1.5),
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
      backgroundColor: cores.cartao,
      indicatorColor: cores.verdeSuave,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (estados) => IconThemeData(
          color: estados.contains(WidgetState.selected)
              ? cores.destaque
              : cores.tintaSuave,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (estados) => TextStyle(
          fontSize: 12,
          fontWeight: estados.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w600,
          color: estados.contains(WidgetState.selected)
              ? cores.destaque
              : cores.tintaSuave,
        ),
      ),
    ),
  );
}
