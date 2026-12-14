import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../marca_app.dart';
import '../tema.dart';

/// Tela de abertura (Splash Screen) exibida durante a inicialização do banco
/// local, dando continuidade visual direta à Launch Screen nativa.
class TelaSplash extends StatefulWidget {
  const TelaSplash({super.key});

  @override
  State<TelaSplash> createState() => _TelaSplashState();
}

class _TelaSplashState extends State<TelaSplash>
    with SingleTickerProviderStateMixin {
  late final _controlador = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
  )..forward();

  late final _escala = CurvedAnimation(
    parent: _controlador,
    curve: Curves.easeOutBack,
  );

  late final _opacidade = CurvedAnimation(
    parent: _controlador,
    curve: Curves.easeOut,
  );

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Cores.verde,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: FadeTransition(
              opacity: _opacidade,
              child: ScaleTransition(
                scale: _escala,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const EmblemaApp(tamanho: 112, bordaClara: true),
                    const SizedBox(height: 20),
                    Text(
                      nomeDoApp,
                      style: textos.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Conceitos fitness, um passo de cada vez',
                      textAlign: TextAlign.center,
                      style: textos.bodyLarge?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 32),
                    const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Cores.trofeu,
                        semanticsLabel: 'Carregando aplicativo',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
