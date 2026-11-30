#!/usr/bin/env bash
# Remove mic-tray integration without deleting the user's settings.
set -Eeuo pipefail

HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
CONFIG_DIR="$HOME/.config"
BIN_DIR="$HOME/.local/bin"
SERVICE_FILE="$CONFIG_DIR/systemd/user/mic-clean.service"
DESKTOP_FILE="$CONFIG_DIR/autostart/mic-tray.desktop"

systemctl --user disable --now mic-clean.service >/dev/null 2>&1 || true

# Remove only mic-tray's private spectral-denoise Pulse modules. User settings
# and unrelated audio modules are deliberately left untouched.
if command -v pactl >/dev/null 2>&1; then
    while IFS=$'\t' read -r id name args; do
        if [[ "$name" == module-remap-source && "$args" == *"source_name=mic.denoise"* ]] ||
           [[ "$name" == module-null-sink && "$args" == *"sink_name=mic.denoise.sink"* ]]; then
            pactl unload-module "$id" >/dev/null 2>&1 || true
        fi
    done < <(pactl list short modules 2>/dev/null || true)
fi

for name in mic-tray bt-reset; do
    path="$BIN_DIR/$name"
    if [[ -L "$path" && "$(readlink -f "$path")" == "$(readlink -f "$HERE/$name")" ]]; then
        rm -- "$path"
    fi
done

restore_or_remove() {
    local dest="$1" backup="$1.mic-tray-backup"
    if [[ -f "$backup" ]]; then
        mv -f -- "$backup" "$dest"
    else
        rm -f -- "$dest"
    fi
}
[[ ! -e "$SERVICE_FILE" ]] || restore_or_remove "$SERVICE_FILE"
[[ ! -e "$DESKTOP_FILE" ]] || restore_or_remove "$DESKTOP_FILE"
systemctl --user daemon-reload >/dev/null 2>&1 || true

SWAY_CONFIG="$CONFIG_DIR/sway/config"
if [[ -f "$SWAY_CONFIG" ]] && grep -Fq '# mic-tray: tepsi uygulaması' "$SWAY_CONFIG"; then
    tmp="$(mktemp)"
    awk '
        $0 == "# mic-tray: tepsi uygulaması" { skip=1; next }
        skip && $0 == "# /mic-tray" { skip=0; next }
        !skip { print }
    ' "$SWAY_CONFIG" > "$tmp"
    cat "$tmp" > "$SWAY_CONFIG"
    rm -f "$tmp"
fi

printf 'mic-tray kaldırıldı. Kullanıcı ayarları ve PipeWire yapılandırması korunmuştur.\n'
