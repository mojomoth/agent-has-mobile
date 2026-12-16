#!/usr/bin/env bash
set -euo pipefail
deps=false
accept=false
for arg in "$@"; do
    case "$arg" in
        --deps) deps=true ;;
        --accept-licenses) accept=true ;;
        *) echo 'Usage: ./setup.sh [--deps] [--accept-licenses]' >&2; exit 2 ;;
    esac
done
if [[ $(uname -sm) != 'Linux x86_64' ]]; then
    echo 'Local emulator setup requires x86_64 Linux. Use MOBILE_SERIAL with an existing adb device elsewhere.' >&2
    exit 1
fi
retry_download() {
    local delay
    for delay in 5 20; do
        "$@" && return 0
        echo "Download failed. Retrying in ${delay}s..." >&2
        sleep "$delay"
    done
    "$@"
}
if $deps; then
    sudo_cmd=()
    if (( EUID != 0 )); then sudo_cmd=(sudo); fi
    retry_download "${sudo_cmd[@]}" apt-get update
    "${sudo_cmd[@]}" env DEBIAN_FRONTEND=noninteractive apt-get -o Acquire::Retries=3 install -y --no-install-recommends \
        ca-certificates curl unzip git tesseract-ocr tesseract-ocr-kor python3 python3-venv openjdk-17-jre-headless \
        xvfb xauth libgl1 libx11-xcb1 libdbus-1-3 libpulse0 libnss3 libxcomposite1 libxcursor1 libxi6 libxtst6 \
        libxrandr2 libxkbcommon-x11-0 libxcb-cursor0 libxcb-icccm4 libxcb-image0 \
        libxcb-keysyms1 libxcb-render-util0 libfontconfig1 fonts-dejavu-core
fi
umask 077
root=${MOBILE_HOME:-"$HOME/.local/share/agent-has-mobile"}
export ANDROID_HOME=${MOBILE_SDK:-"$root/sdk"}
export ANDROID_SDK_ROOT="$ANDROID_HOME" ANDROID_AVD_HOME="$root/avd"
mkdir -p "$ANDROID_HOME/cmdline-tools" "$ANDROID_AVD_HOME"
bin="$ANDROID_HOME/cmdline-tools/latest/bin"
if [[ ! -x "$bin/sdkmanager" ]]; then
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    curl -fLSs --retry 3 https://dl.google.com/android/repository/commandlinetools-linux-13114758_latest.zip -o "$tmp/tools.zip"
    echo "7ec965280a073311c339e571cd5de778b9975026cfcbe79f2b1cdcb1e15317ee  $tmp/tools.zip" | sha256sum -c -
    unzip -q "$tmp/tools.zip" -d "$tmp"
    mv -T "$tmp/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
fi
image="system-images;android-${MOBILE_API:-34};google_apis;x86_64"
name="agent_phone_${MOBILE_API:-34}"
sdkmanager() { "$bin/sdkmanager" --sdk_root="$ANDROID_HOME" "$@"; }
if $accept; then
    echo "Installing Android emulator, platform-tools and $image"
    install_packages() {
        (yes 2>/dev/null || true) | sdkmanager platform-tools emulator "$image"
    }
    retry_download install_packages | tr '\r' '\n' | sed '/^\[/d'
else
    sdkmanager platform-tools emulator "$image"
fi
if [[ ! -f "$ANDROID_AVD_HOME/$name.ini" ]]; then
    echo no | "$bin/avdmanager" create avd -n "$name" -k "$image" -d pixel_2
    cat >> "$ANDROID_AVD_HOME/$name.avd/config.ini" <<'CONFIG'

hw.keyboard=yes
hw.lcd.width=720
hw.lcd.height=1280
hw.lcd.density=320
showDeviceFrame=no
CONFIG
fi
python3 -m venv "$root/input"
"$root/input/bin/python" -m pip install --disable-pip-version-check -q 'uiautomator2==3.7.0' Pillow
"$(dirname "$0")/phone" doctor
