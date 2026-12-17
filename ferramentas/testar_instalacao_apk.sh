#!/usr/bin/env bash
# Usado pelo workflow "Testar instalação do APK". Espera novo.apk (e, se
# houver, anterior.apk) na pasta atual e um emulador conectado no adb.
set -uo pipefail

pacote=br.edu.utfpr.plataforma_fitness
falhou=0

instalar() { # rótulo, argumentos do adb install
  local rotulo=$1
  shift
  echo "::group::$rotulo"
  local saida
  saida=$(adb install "$@" 2>&1)
  echo "$saida"
  echo "::endgroup::"
  if grep -q '^Success' <<<"$saida"; then
    echo "RESULTADO $rotulo: OK"
    return 0
  fi
  echo "RESULTADO $rotulo: FALHOU ($(grep -o 'INSTALL_[A-Z_]*' <<<"$saida" | head -1))"
  return 1
}

adb uninstall "$pacote" >/dev/null 2>&1 || true

if [ -f anterior.apk ]; then
  # Informativo: mostra o que acontece ao atualizar da versão anterior.
  instalar "Instalar a versão anterior" anterior.apk || falhou=1
  instalar "Atualizar da anterior para a nova" -r novo.apk || true
  adb uninstall "$pacote" >/dev/null 2>&1 || true
fi

instalar "Instalação limpa da nova" novo.apk || falhou=1
instalar "Atualizar por cima com a mesma chave" -r novo.apk || falhou=1

mkdir -p capturas
capturar() { # nome do arquivo
  adb shell screencap -p "/sdcard/$1.png" && adb pull "/sdcard/$1.png" "capturas/$1.png" >/dev/null
}

echo "::group::Abrir o app"
# Abertura a frio: a primeira captura pega a abertura do sistema (Android 12+).
adb shell am force-stop "$pacote"
adb shell monkey -p "$pacote" -c android.intent.category.LAUNCHER 1
sleep 0.4
capturar 1-abertura-sistema
sleep 15
capturar 2-app-aberto
pid=$(adb shell pidof "$pacote" | tr -d '\r')
adb logcat -d -s AndroidRuntime:E flutter:* | tail -n 40
echo "::endgroup::"
if [ -n "$pid" ]; then
  echo "RESULTADO Abrir o app: OK (processo $pid)"
else
  echo "RESULTADO Abrir o app: FALHOU (o processo não está rodando)"
  falhou=1
fi

# Ícone na grade de apps (ícone adaptável recortado pelo launcher).
adb shell input keyevent KEYCODE_HOME
sleep 2
adb shell input swipe 540 1800 540 400 300
sleep 2
capturar 3-grade-de-apps

exit $falhou
