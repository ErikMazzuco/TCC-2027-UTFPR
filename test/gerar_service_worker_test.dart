import 'package:flutter_test/flutter_test.dart';

import '../ferramentas/gerar_service_worker.dart';

void main() {
  group('gerador do service worker (#40)', () {
    test('a instalação guarda o app, mas não o CanvasKit nem os mapas', () {
      expect(guardarNaInstalacao('index.html'), isTrue);
      expect(guardarNaInstalacao('main.dart.js'), isTrue);
      expect(guardarNaInstalacao('sqlite3.wasm'), isTrue);
      expect(
        guardarNaInstalacao('assets/fonts/MaterialIcons-Regular.otf'),
        isTrue,
      );

      expect(guardarNaInstalacao('canvaskit/canvaskit.wasm'), isFalse);
      expect(guardarNaInstalacao('canvaskit/chromium/canvaskit.wasm'), isFalse);
      expect(guardarNaInstalacao('flutter.js.map'), isFalse);
      expect(guardarNaInstalacao('canvaskit/skwasm.js.symbols'), isFalse);
      expect(guardarNaInstalacao('flutter_service_worker.js'), isFalse);
      expect(guardarNaInstalacao('sw.js'), isFalse);
    });

    test('a versão muda quando um arquivo muda, e só nesse caso', () {
      final a = impressaoDigital([
        [1, 2, 3],
        [4],
      ]);
      expect(
        impressaoDigital([
          [1, 2, 3],
          [4],
        ]),
        a,
      );
      expect(
        impressaoDigital([
          [1, 2, 3],
          [5],
        ]),
        isNot(a),
      );
      expect(
        impressaoDigital([
          [1, 2],
          [3, 4],
        ]),
        isNot(a),
        reason: 'mover bytes entre arquivos também muda a versão',
      );
      expect(a, matches(RegExp(r'^[0-9a-f]{16}$')));
    });

    test('o modelo recebe a versão e a lista de arquivos', () {
      final sw = montarServiceWorker(
        modelo: "const VERSAO = '__VERSAO__';\nconst ARQUIVOS = __ARQUIVOS__;",
        versao: 'abc123',
        arquivos: ['index.html', 'main.dart.js'],
      );
      expect(sw, contains("const VERSAO = 'abc123';"));
      expect(sw, contains('"index.html"'));
      expect(sw, contains('"main.dart.js"'));
      expect(sw, isNot(contains('__')));
    });

    test('um modelo sem os marcadores é recusado', () {
      expect(
        () => montarServiceWorker(
          modelo: 'self.addEventListener("fetch", () => {});',
          versao: 'x',
          arquivos: const [],
        ),
        throwsFormatException,
      );
    });
  });
}
