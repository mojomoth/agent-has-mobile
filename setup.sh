#!/usr/bin/env bash
set -euo pipefail
deps=false
accept=false
artemis=false
for arg in "$@"; do
    case "$arg" in
        --deps) deps=true ;;
        --accept-licenses) accept=true ;;
        --artemis) artemis=true ;;
        *) echo 'Usage: ./setup.sh [--deps] [--accept-licenses] [--artemis]' >&2; exit 2 ;;
    esac
done
if [[ $(uname -sm) != 'Linux x86_64' ]]; then
    echo 'Local emulator setup requires x86_64 Linux. Use MOBILE_SERIAL with an existing adb device elsewhere.' >&2
    exit 1
fi
if $deps; then
    sudo_cmd=()
    if (( EUID != 0 )); then sudo_cmd=(sudo); fi
    "${sudo_cmd[@]}" apt-get update
    "${sudo_cmd[@]}" env DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        ca-certificates curl unzip git python3 python3-venv openjdk-17-jre-headless \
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
    (yes || true) | sdkmanager --licenses >/dev/null
    echo "Installing Android emulator, platform-tools and $image"
    sdkmanager platform-tools emulator "$image" | tr '\r' '\n' | sed '/^\[/d'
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
if $artemis; then
    rev=351ca8422f7b5b54e80a9c1ce03a222e02415b6b
    dir="$root/artemis"
    if ! command -v uv >/dev/null; then
        python3 -m venv "$root/tools"
        "$root/tools/bin/pip" install uv
        export PATH="$root/tools/bin:$PATH"
    fi
    if [[ ! -d "$dir/.git" ]]; then
        git init -q "$dir"
        git -C "$dir" remote add origin https://github.com/google/artemis.git
    fi
    git -C "$dir" fetch --depth=1 origin "$rev"
    git -C "$dir" checkout --detach "$rev"
    (cd "$dir" && uv sync --frozen --no-dev --python 3.12)
fi
"$(dirname "$0")/phone" doctor
