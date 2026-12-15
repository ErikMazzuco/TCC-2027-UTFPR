// Service worker do FitTrilha (#40).
//
// Modelo: ferramentas/gerar_service_worker.dart troca os marcadores de versão
// e de arquivos e grava o resultado em build/web/sw.js.
//
// Estratégia:
// - Com internet, tudo vem da rede (a versão publicada aparece ao abrir) e a
//   cópia guardada é atualizada.
// - Sem internet, o app abre com a última versão guardada por completo.
// - Cada versão do site tem o próprio cache, preenchido inteiro na instalação,
//   para nunca misturar arquivos de versões diferentes.
'use strict';

const VERSAO = '__VERSAO__';
const ARQUIVOS = __ARQUIVOS__;

const PREFIXO = 'fittrilha-';
const CACHE = `${PREFIXO}${VERSAO}`;
const FONTES_EXTERNAS = 'https://fonts.gstatic.com/';
const ESCOPO = self.registration.scope;

const enderecoNoEscopo = (caminho) => new URL(caminho, ESCOPO).href;
const ESSENCIAIS = ['./', ...ARQUIVOS].map(enderecoNoEscopo);
const podeGuardar = (endereco) =>
  endereco.startsWith(ESCOPO) || endereco.startsWith(FONTES_EXTERNAS);

/** Baixa da rede (sem cache HTTP) e guarda; falha se a resposta não for 200. */
async function baixarEGuardar(cache, endereco) {
  const resposta = await fetch(new Request(endereco, { cache: 'reload' }));
  if (resposta.status !== 200 && resposta.type !== 'opaque') {
    throw new Error(`${endereco}: HTTP ${resposta.status}`);
  }
  await cache.put(endereco, resposta);
}

/** Endereços guardados durante o uso por versões anteriores. */
async function enderecosDeVersoesAnteriores() {
  const enderecos = new Set();
  for (const nome of await caches.keys()) {
    if (!nome.startsWith(PREFIXO) || nome === CACHE) continue;
    const antigo = await caches.open(nome);
    for (const pedido of await antigo.keys()) enderecos.add(pedido.url);
  }
  return enderecos;
}

self.addEventListener('install', (evento) => {
  evento.waitUntil(
    (async () => {
      const cache = await caches.open(CACHE);
      // Tudo ou nada: se faltar um arquivo, a versão anterior continua valendo.
      for (const endereco of ESSENCIAIS) await baixarEGuardar(cache, endereco);

      // O que versões anteriores guardaram durante o uso (variante do CanvasKit,
      // fontes externas) é baixado de novo, já na versão atual.
      for (const endereco of await enderecosDeVersoesAnteriores()) {
        if (!podeGuardar(endereco) || (await cache.match(endereco))) continue;
        await baixarEGuardar(cache, endereco).catch(() => {});
      }
      await self.skipWaiting();
    })(),
  );
});

self.addEventListener('activate', (evento) => {
  evento.waitUntil(
    (async () => {
      for (const nome of await caches.keys()) {
        if (nome.startsWith(PREFIXO) && nome !== CACHE) await caches.delete(nome);
      }
      await self.clients.claim();
    })(),
  );
});

/** Pedido da página: guardar os arquivos que ela usou para abrir. */
self.addEventListener('message', (evento) => {
  if (evento.data?.tipo !== 'guardar') return;
  evento.waitUntil(
    (async () => {
      const cache = await caches.open(CACHE);
      for (const endereco of evento.data.enderecos ?? []) {
        if (!podeGuardar(endereco) || endereco.endsWith('/sw.js')) continue;
        if (await cache.match(endereco, { ignoreSearch: true })) continue;
        await baixarEGuardar(cache, endereco).catch(() => {});
      }
    })(),
  );
});

/** Atualiza a cópia guardada só quando o arquivo mudou (pela ETag). */
async function atualizarCopia(cache, pedido, resposta) {
  const guardada = await cache.match(pedido);
  const etag = resposta.headers.get('etag');
  if (guardada && etag && guardada.headers.get('etag') === etag) return;
  await cache.put(pedido, resposta);
}

/** Rede primeiro; sem rede, a cópia guardada. */
async function primeiroDaRede(evento) {
  const pedido = evento.request;
  const cache = await caches.open(CACHE);
  try {
    // 'no-cache': sempre confere com o servidor (uma resposta 304 é rápida).
    // Sem isso, o cache HTTP do navegador pode devolver um arquivo da versão
    // anterior e misturar versões na cópia guardada.
    const resposta = await fetch(pedido.url, { cache: 'no-cache' });
    // Os arquivos essenciais só mudam numa versão nova do service worker:
    // aqui se guarda só o resto (a variante do CanvasKit, por exemplo).
    const guardarAgora =
      resposta.status === 200 &&
      resposta.type === 'basic' &&
      pedido.mode !== 'navigate' &&
      !ESSENCIAIS.includes(pedido.url);
    if (guardarAgora) {
      evento.waitUntil(atualizarCopia(cache, pedido, resposta.clone()));
    }
    return resposta;
  } catch (erro) {
    const guardada =
      (await cache.match(pedido, { ignoreSearch: true })) ??
      (pedido.mode === 'navigate'
        ? await cache.match(enderecoNoEscopo('./'))
        : undefined);
    if (guardada) return guardada;
    throw erro;
  }
}

/** Fontes externas não mudam de conteúdo: cache primeiro. */
async function primeiroDoCache(pedido) {
  const cache = await caches.open(CACHE);
  const guardada = await cache.match(pedido);
  if (guardada) return guardada;
  const resposta = await fetch(pedido);
  if (resposta.ok || resposta.type === 'opaque') {
    await cache.put(pedido, resposta.clone());
  }
  return resposta;
}

self.addEventListener('fetch', (evento) => {
  const pedido = evento.request;
  if (pedido.method !== 'GET') return;
  if (pedido.url.startsWith(FONTES_EXTERNAS)) {
    evento.respondWith(primeiroDoCache(pedido));
  } else if (pedido.url.startsWith(ESCOPO)) {
    evento.respondWith(primeiroDaRede(evento));
  }
});
