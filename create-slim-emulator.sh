#!/usr/bin/env bash
# Creates "Slim_Play", the lightweight Android emulator used in the course:
# Pixel 5, Android 16 (API 36) with Google Play, no cameras, no audio.
# macOS only. Needs Android Studio with "Android SDK Command-line Tools" installed.
set -euo pipefail

AVD_NAME="Slim_Play"
API=36
SDK="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
AVD_HOME="${ANDROID_AVD_HOME:-$HOME/.android/avd}"
ABI=$([ "$(uname -m)" = "arm64" ] && echo arm64-v8a || echo x86_64)
IMAGE="system-images;android-$API;google_apis_playstore;$ABI"
START="emulator -avd $AVD_NAME -memory 4096 -cores 4 -no-snapshot -no-boot-anim"

CONFIG="$AVD_HOME/$AVD_NAME.avd/config.ini"

# hw.audioOutput=no is written last, so it marks a finished setup.
if grep -q '^hw.audioOutput=no' "$CONFIG" 2>/dev/null; then
  echo "Емулятор $AVD_NAME вже створено. Запуск:"
  echo "  $START"
  exit 0
fi

# An earlier run may have created the AVD and stopped before the tuning below.
if [ ! -d "$AVD_HOME/$AVD_NAME.avd" ]; then
  # sdkmanager needs Java 17+; fall back to the JDK bundled with Android Studio.
  [ -x "${JAVA_HOME:-}/bin/java" ] || export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"

  BIN="$SDK/cmdline-tools/latest/bin"
  if [ ! -x "$BIN/sdkmanager" ]; then
    echo "Не знайдено Android SDK Command-line Tools у $SDK."
    echo "Встановіть їх: Android Studio → More Actions → SDK Manager → SDK Tools → Android SDK Command-line Tools (latest)."
    exit 1
  fi

  echo "Завантажую Android $API з Google Play. Це кілька гігабайтів, зачекайте."
  (set +o pipefail; yes | "$BIN/sdkmanager" --licenses >/dev/null)
  "$BIN/sdkmanager" "platform-tools" "emulator" "platforms;android-$API" "$IMAGE" < /dev/null

  echo "Створюю емулятор $AVD_NAME..."
  echo "no" | "$BIN/avdmanager" create avd --name "$AVD_NAME" --package "$IMAGE" --device pixel_5
fi

set_config() {
  if grep -q "^$1=" "$CONFIG"; then
    sed -i '' "s|^$1=.*|$1=$2|" "$CONFIG"
  else
    echo "$1=$2" >> "$CONFIG"
  fi
}
set_config hw.ramSize 1536
set_config hw.cpu.ncore 2
set_config vm.heapSize 256
set_config disk.dataPartition.size 6G
set_config hw.camera.back none
set_config hw.camera.front none
set_config hw.audioInput no
set_config hw.keyboard yes
set_config hw.gpu.enabled yes
set_config hw.gpu.mode host
set_config PlayStore.enabled yes
set_config hw.audioOutput no

echo
echo "Готово. Запуск емулятора:"
echo "  $START"
