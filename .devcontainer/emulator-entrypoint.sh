#!/usr/bin/env bash
set -euo pipefail

AVD_NAME="${AVD_NAME:-magic_king_phone}"
AVD_DEVICE="${AVD_DEVICE:-pixel_6}"
SYSTEM_IMAGE="system-images;android-34;google_apis;x86_64"
GPU_MODE="${EMULATOR_GPU_MODE:-host}"
AVD_DIR="/root/.android/avd/${AVD_NAME}.avd"

if [ ! -d "${AVD_DIR}" ]; then
  echo "📱 Criando AVD replicável (${AVD_NAME} / ${AVD_DEVICE})..."
  echo "no" | avdmanager create avd \
    -n "${AVD_NAME}" \
    -k "${SYSTEM_IMAGE}" \
    --device "${AVD_DEVICE}" \
    --force

  CONFIG_INI="${AVD_DIR}/config.ini"
  {
    echo "hw.keyboard=yes"
    echo "showDeviceFrame=yes"
    echo "hw.gpu.enabled=yes"
    echo "hw.gpu.mode=${GPU_MODE}"
  } >> "${CONFIG_INI}"
else
  sed -i "s/^hw\.gpu\.mode=.*/hw.gpu.mode=${GPU_MODE}/" "${AVD_DIR}/config.ini" || true
fi

# Limpa locks e arquivos de quickboot órfãos de execuções anteriores
rm -f "${AVD_DIR}/"*.lock "${AVD_DIR}/quickbootChoice.ini"

if [ -r /dev/kvm ] && [ -w /dev/kvm ]; then
  echo "✅ /dev/kvm acessível"
else
  echo "⚠️  /dev/kvm SEM permissão de leitura/escrita"
fi

# Inicializa o servidor ADB local (gera chave adbkey)
adb start-server || true

# Faz bind do socat apenas no IP da rede Docker (evita conflito com 127.0.0.1:5555 do emulador)
CONTAINER_IP="$(hostname -i | awk '{print $1}')"
socat "TCP-LISTEN:5555,bind=${CONTAINER_IP},fork,reuseaddr" TCP:127.0.0.1:5555 &

echo "🚀 Iniciando emulador ${AVD_NAME} na GPU real (${GPU_MODE}, IP: ${CONTAINER_IP})..."
emulator \
  -avd "${AVD_NAME}" \
  -gpu "${GPU_MODE}" \
  -cores 6 \
  -memory 4096 \
  -ports 5554,5555 \
  -no-window \
  -no-audio \
  -no-metrics \
  -no-boot-anim \
  -no-snapshot &
EMU_PID=$!

TOOLBAR_PID=""
cleanup() {
  [ -n "${TOOLBAR_PID}" ] && kill "${TOOLBAR_PID}" 2>/dev/null || true
  kill "${EMU_PID}" 2>/dev/null || true
}
trap cleanup EXIT TERM INT

echo "⏳ Aguardando Android concluir o boot..."
adb -s emulator-5554 wait-for-device 2>/dev/null || true
until [ "$(adb -s emulator-5554 shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = "1" ]; do
  if ! kill -0 "${EMU_PID}" 2>/dev/null; then
    echo "❌ Emulador encerrou antes de concluir o boot."
    exit 1
  fi
  sleep 2
done

# Ativa a barra clássica de 3 botões (Voltar, Home, Recentes) e libera rotação controlada pelos apps
adb -s emulator-5554 shell cmd overlay enable com.android.internal.systemui.navbar.threebutton 2>/dev/null || true
adb -s emulator-5554 shell wm set-ignore-orientation-request false 2>/dev/null || true
adb -s emulator-5554 shell wm fixed-to-user-rotation disabled 2>/dev/null || true
adb -s emulator-5554 shell wm user-rotation free 2>/dev/null || true
adb -s emulator-5554 shell settings put system accelerometer_rotation 1 2>/dev/null || true

echo "✅ Android boot concluído! Pronto para conectar via Dev Container (adb connect emulator:5555)"
sleep 1

# Abre a barra de controles lateral
if [ -f /usr/local/bin/emulator-toolbar.py ]; then
  python3 /usr/local/bin/emulator-toolbar.py &
  TOOLBAR_PID=$!
fi

echo "📱 Abrindo tela do celular (scrcpy)..."
ADB="/opt/android-sdk/platform-tools/adb" \
SCRCPY_SERVER_PATH="/opt/scrcpy/scrcpy-server" \
LIBGL_ALWAYS_SOFTWARE=1 \
GALLIUM_DRIVER=llvmpipe \
SDL_VIDEODRIVER=x11 \
SDL_RENDER_DRIVER=software \
/opt/scrcpy/scrcpy \
  -s emulator-5554 \
  --window-title="Magic King (Pixel 6)" \
  --no-audio \
  --max-size=1000 \
  --max-fps=60 \
  --video-bit-rate=8M \
  --window-x=100 \
  --window-y=60 \
  --render-driver=software || echo "⚠️ Janela do scrcpy encerrada."

[ -n "${TOOLBAR_PID}" ] && kill "${TOOLBAR_PID}" 2>/dev/null || true
wait "${EMU_PID}"
