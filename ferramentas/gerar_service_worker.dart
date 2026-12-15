/// Gera o service worker do FitTrilha (`sw.js`) dentro do site já compilado,
/// para o app instalado abrir sem internet (#40).
///
/// Uso, depois de `flutter build web`:
///
/// ```
/// dart run ferramentas/gerar_service_worker.dart build/web
/// ```
///
/// O modelo fica em `ferramentas/service_worker.js`. A versão é uma impressão
/// digital do modelo e do conteúdo do site: se nada mudou (por exemplo, só
/// documentação), o service worker continua igual e ninguém baixa o app de
/// novo.
library;

import 'dart:convert';
import 'dart:io';

/// Arquivos que nunca entram no service worker nem na versão.
bool ignorarNoSite(String caminho) =>
    caminho == 'sw.js' ||
    caminho == 'flutter_service_worker.js' ||
    caminho == '.last_build_id' ||
    caminho.endsWith('.map') ||
    caminho.endsWith('.symbols');

/// Arquivos baixados já na instalação do service worker.
///
/// O CanvasKit fica de fora: o site traz várias variantes e cada navegador usa
/// só uma; ela é guardada quando a página termina de abrir.
bool guardarNaInstalacao(String caminho) =>
    !ignorarNoSite(caminho) && !caminho.startsWith('canvaskit/');

/// Impressão digital FNV-1a de 64 bits, em hexadecimal.
///
/// Não é criptográfica: só precisa mudar quando algum arquivo muda.
String impressaoDigital(Iterable<List<int>> partes) {
  const primo = 0x100000001b3;
  var hash = 0xcbf29ce484222325;
  for (final parte in partes) {
    for (final byte in parte) {
      hash = (hash ^ byte) * primo;
    }
    // Separa um arquivo do outro, para "ab"+"c" não valer o mesmo que "a"+"bc".
    hash = (hash ^ 0xff) * primo;
  }
  // O int da VM é de 64 bits com sinal: monta o hexadecimal em duas metades.
  String metade(int valor) =>
      (valor & 0xffffffff).toRadixString(16).padLeft(8, '0');
  return metade(hash >> 32) + metade(hash);
}

/// Monta o `sw.js` a partir do modelo.
String montarServiceWorker({
  required String modelo,
  required String versao,
  required List<String> arquivos,
}) {
  if (!modelo.contains('__VERSAO__') || !modelo.contains('__ARQUIVOS__')) {
    throw const FormatException(
      'O modelo precisa de __VERSAO__ e __ARQUIVOS__.',
    );
  }
  final lista = const JsonEncoder.withIndent('  ').convert(arquivos);
  return modelo
      .replaceFirst('__VERSAO__', versao)
      .replaceFirst('__ARQUIVOS__', lista);
}

void main(List<String> argumentos) {
  final site = Directory(argumentos.isEmpty ? 'build/web' : argumentos.first);
  if (!site.existsSync()) {
    stderr.writeln('Pasta do site não encontrada: ${site.path}');
    exit(1);
  }

  final arquivos =
      site
          .listSync(recursive: true)
          .whereType<File>()
          .map(
            (arquivo) => arquivo.path
                .substring(site.path.length + 1)
                .replaceAll(r'\', '/'),
          )
          .where((caminho) => !ignorarNoSite(caminho))
          .toList()
        ..sort();

  final modelo = File(
    '${File.fromUri(Platform.script).parent.path}/service_worker.js',
  ).readAsStringSync();

  // O modelo entra na versão: mudar o service worker também renova o cache.
  final versao = impressaoDigital([
    utf8.encode(modelo),
    for (final caminho in arquivos) ...[
      utf8.encode(caminho),
      File('${site.path}/$caminho').readAsBytesSync(),
    ],
  ]);
  final paraInstalar = arquivos.where(guardarNaInstalacao).toList();
  File('${site.path}/sw.js').writeAsStringSync(
    montarServiceWorker(modelo: modelo, versao: versao, arquivos: paraInstalar),
  );

  stdout.writeln(
    'sw.js gerado: versão $versao, ${paraInstalar.length} arquivos na '
    'instalação.',
  );
}
