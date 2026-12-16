#!/usr/bin/env bash
# Unattended installation accepts the licenses for the required Android SDK packages.
set -euo pipefail
cd "$(dirname "$0")"
root=${MOBILE_HOME:-"$HOME/.local/share/agent-has-mobile"}
if [[ -n ${MOBILE_SERIAL:-} ]]; then
    echo 'Unset MOBILE_SERIAL to install a managed phone.' >&2
    exit 1
fi
fresh=false
if [[ ! -f "$root/avd/agent_phone_${MOBILE_API:-34}.ini" ]]; then
    fresh=true
fi
options=(--accept-licenses)
if (( EUID == 0 )) || (command -v sudo >/dev/null && sudo -n true 2>/dev/null); then
    options+=(--deps)
fi
./setup.sh "${options[@]}"
umask 077
mkdir -p "$root/bin" "$HOME/.local/bin"
install -m 700 phone "$root/bin/phone"
install -m 600 android_helper.py "$root/bin/android_helper.py"
# Keep an unrelated command with the same name untouched.
link="$HOME/.local/bin/phone"
if [[ ! -e $link && ! -L $link ]]; then
    ln -s "$root/bin/phone" "$link"
fi
skill="$HOME/.agents/skills/agent-has-mobile"
mkdir -p "$skill"
if [[ ! -e "$skill/SKILL.md" ]] || [[ -f "$skill/.installed-by-agent-has-mobile" ]]; then
    install -m 600 SKILL.md "$skill/SKILL.md"
    touch "$skill/.installed-by-agent-has-mobile"
fi
"$root/bin/phone" start
# On a new guest the launcher may still be blank after Android reports boot completion.
if $fresh; then
    "$root/bin/phone" settings
fi
"$root/bin/phone" shot "$root/ready.png"
echo "Android ready. Use $root/bin/phone from any directory."
