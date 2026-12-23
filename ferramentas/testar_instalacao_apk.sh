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

# Toca no elemento com o texto indicado. A tela do Flutter só se descreve para o
# sistema quando alguém pergunta, então a primeira leitura pode vir vazia.
tocar_em() { # texto
  local centro
  for _ in 1 2 3 4 5 6; do
    adb shell uiautomator dump /sdcard/tela.xml >/dev/null 2>&1
    centro=$(adb shell cat /sdcard/tela.xml 2>/dev/null | TEXTO="$1" python3 -c '
import os, re, sys
for no in re.findall(r"<node[^>]*>", sys.stdin.read()):
    if os.environ["TEXTO"] in no:
        x1, y1, x2, y2 = map(int, re.search(r"bounds=.\[(\d+),(\d+)\]\[(\d+),(\d+)\]", no).groups())
        print((x1 + x2) // 2, (y1 + y2) // 2)
        break')
    if [ -n "$centro" ]; then
      # shellcheck disable=SC2086
      adb shell input tap $centro
      return 0
    fi
    sleep 2
  done
  return 1
}

# Entrada com o Google (#61): o botão abre o navegador, e o endereço da volta
# leva ao app que já estava aberto, sem criar uma segunda cópia dele.
echo "::group::Entrar com o Google"
tocar_em Pular || echo "A apresentação não apareceu."
sleep 4
capturar 3-login
if tocar_em "Continuar com o Google"; then
  sleep 8
  capturar 4-pagina-do-google
  na_frente=$(adb shell dumpsys activity activities | grep -m1 -E 'topResumedActivity|mResumedActivity')
  echo "Na frente: $na_frente"
  if grep -q "$pacote" <<<"$na_frente"; then
    echo "RESULTADO Abrir a página do Google: FALHOU (o app continua na frente)"
    falhou=1
  else
    echo "RESULTADO Abrir a página do Google: OK"
  fi
else
  echo "RESULTADO Abrir a página do Google: FALHOU (sem o botão no login)"
  falhou=1
fi
adb shell am start -W -a android.intent.action.VIEW \
  -c android.intent.category.BROWSABLE \
  -d "'br.edu.utfpr.fittrilha://entrar?error=access_denied&error_description=teste'"
sleep 5
capturar 5-volta-do-google
copias=$(adb shell dumpsys activity activities | grep -cE "Hist +#[0-9]+: ActivityRecord\{[^}]*$pacote/")
na_frente=$(adb shell dumpsys activity activities | grep -m1 -E 'topResumedActivity|mResumedActivity')
adb logcat -d -s AndroidRuntime:E flutter:* | tail -n 20
echo "::endgroup::"
if [ "$copias" = 1 ] && grep -q "$pacote" <<<"$na_frente"; then
  echo "RESULTADO Voltar do Google para o app: OK"
else
  echo "RESULTADO Voltar do Google para o app: FALHOU ($copias cópias; na frente: $na_frente)"
  falhou=1
fi

# Ícone na grade de apps (ícone adaptável recortado pelo launcher).
adb shell input keyevent KEYCODE_HOME
sleep 2
adb shell input swipe 540 1800 540 400 300
sleep 2
capturar 6-grade-de-apps

exit $falhou
