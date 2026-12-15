{{flutter_js}}
{{flutter_build_config}}

// Sem `serviceWorkerSettings`: o service worker que o Flutter gera está
// obsoleto e só se desregistra. O FitTrilha usa o próprio (sw.js), gerado na
// publicação por ferramentas/gerar_service_worker.dart (#40).
_flutter.loader.load();

(function registrarServiceWorker() {
  const emDesenvolvimento = _flutter.buildConfig.builds.some(
    (build) => build && build.compileTarget === 'dartdevc',
  );
  if (emDesenvolvimento || !('serviceWorker' in navigator)) return;

  navigator.serviceWorker.register('sw.js').catch((erro) => {
    console.warn('FitTrilha: service worker não registrado.', erro);
  });

  // No primeiro quadro, este navegador já baixou tudo o que usa para abrir o
  // app, inclusive a variante do CanvasKit que escolheu: o service worker
  // guarda esses arquivos para o app abrir sem internet.
  window.addEventListener(
    'flutter-first-frame',
    () => {
      navigator.serviceWorker.ready.then((registro) => {
        registro.active?.postMessage({
          tipo: 'guardar',
          enderecos: performance
            .getEntriesByType('resource')
            .map((recurso) => recurso.name),
        });
      });
    },
    { once: true },
  );
})();
