import 'package:material_ui/material_ui.dart';

/// Entrada com o Google (#61), no padrão visual que ele exige: o "G" nas cores
/// oficiais, fundo branco ou quase preto e este texto. Por isso as cores não
/// seguem o tema do app.
/// https://developers.google.com/identity/branding-guidelines
class BotaoGoogle extends StatelessWidget {
  const BotaoGoogle({super.key, required this.abrindo, required this.aoTocar});

  /// Mostra que a página do Google está abrindo ou que a entrada está
  /// terminando.
  final bool abrindo;

  /// Nulo deixa o botão desligado.
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final (
      fundo,
      borda,
      tinta,
    ) = Theme.of(context).brightness == Brightness.dark
        ? (
            const Color(0xFF131314),
            const Color(0xFF8E918F),
            const Color(0xFFE3E3E3),
          )
        : (Colors.white, const Color(0xFF747775), const Color(0xFF1F1F1F));

    return OutlinedButton(
      onPressed: aoTocar,
      style: OutlinedButton.styleFrom(
        backgroundColor: fundo,
        foregroundColor: tinta,
        disabledForegroundColor: tinta.withValues(alpha: 0.6),
        side: BorderSide(color: borda),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox.square(
            dimension: 20,
            child: abrindo
                ? CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: tinta,
                    semanticsLabel: 'Aguarde',
                  )
                : const CustomPaint(painter: _LogoGoogle()),
          ),
          const SizedBox(width: 10),
          const Flexible(child: Text('Continuar com o Google')),
        ],
      ),
    );
  }
}

/// O "G" do Google, a partir do SVG oficial (48 × 48).
class _LogoGoogle extends CustomPainter {
  const _LogoGoogle();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48, size.height / 48);
    void parte(int cor, Path caminho) =>
        canvas.drawPath(caminho, Paint()..color = Color(cor));

    parte(
      0xFFEA4335,
      Path()
        ..moveTo(24, 9.5)
        ..relativeCubicTo(3.54, 0, 6.71, 1.22, 9.21, 3.6)
        ..relativeLineTo(6.85, -6.85)
        ..cubicTo(35.9, 2.38, 30.47, 0, 24, 0)
        ..cubicTo(14.62, 0, 6.51, 5.38, 2.56, 13.22)
        ..relativeLineTo(7.98, 6.19)
        ..cubicTo(12.43, 13.72, 17.74, 9.5, 24, 9.5)
        ..close(),
    );
    parte(
      0xFF4285F4,
      Path()
        ..moveTo(46.98, 24.55)
        ..relativeCubicTo(0, -1.57, -0.15, -3.09, -0.38, -4.55)
        ..lineTo(24, 20)
        ..relativeLineTo(0, 9.02)
        ..relativeLineTo(12.94, 0)
        ..relativeCubicTo(-0.58, 2.96, -2.26, 5.48, -4.78, 7.18)
        ..relativeLineTo(7.73, 6)
        ..relativeCubicTo(4.51, -4.18, 7.09, -10.36, 7.09, -17.65)
        ..close(),
    );
    parte(
      0xFFFBBC05,
      Path()
        ..moveTo(10.53, 28.59)
        ..relativeCubicTo(-0.48, -1.45, -0.76, -2.99, -0.76, -4.59)
        ..relativeCubicTo(0, -1.6, 0.27, -3.14, 0.76, -4.59)
        ..relativeLineTo(-7.98, -6.19)
        ..cubicTo(0.92, 16.46, 0, 20.12, 0, 24)
        ..relativeCubicTo(0, 3.88, 0.92, 7.54, 2.56, 10.78)
        ..relativeLineTo(7.97, -6.19)
        ..close(),
    );
    parte(
      0xFF34A853,
      Path()
        ..moveTo(24, 48)
        ..relativeCubicTo(6.48, 0, 11.93, -2.13, 15.89, -5.81)
        ..relativeLineTo(-7.73, -6)
        ..relativeCubicTo(-2.15, 1.45, -4.92, 2.3, -8.16, 2.3)
        ..relativeCubicTo(-6.26, 0, -11.57, -4.22, -13.47, -9.91)
        ..relativeLineTo(-7.98, 6.19)
        ..cubicTo(6.51, 42.62, 14.62, 48, 24, 48)
        ..close(),
    );
  }

  @override
  bool shouldRepaint(_LogoGoogle antigo) => false;
}
