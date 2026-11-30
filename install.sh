#!/usr/bin/env bash
# Install mic-tray for the current user. Does not install packages or use sudo.
set -Eeuo pipefail

HERE="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
BIN_DIR="${HOME}/.local/bin"
CONFIG_DIR="$HOME/.config"
SYSTEMD_DIR="$CONFIG_DIR/systemd/user"
AUTOSTART_DIR="$CONFIG_DIR/autostart"
SERVICE_FILE="$SYSTEMD_DIR/mic-clean.service"
DESKTOP_FILE="$AUTOSTART_DIR/mic-tray.desktop"

fail() { printf 'Hata: %s\n' "$*" >&2; exit 1; }

[[ -n "${HOME:-}" && -d "$HOME" ]] || fail 'HOME dizini bulunamadı.'
[[ -f "$HERE/mic-tray" && -f "$HERE/systemd/mic-clean.service" ]] || fail 'Proje dosyaları eksik; betiği proje dizininden çalıştırın.'
[[ -n "${XDG_RUNTIME_DIR:-}" && -S "$XDG_RUNTIME_DIR/bus" ]] || fail 'Kullanıcı D-Bus oturumu bulunamadı. Masaüstü oturumunuz açıkken çalıştırın.'

missing=()
for cmd in python3 systemctl pactl pw-link pw-record pw-cat ffmpeg; do
    command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
done
[[ -x /usr/bin/pipewire ]] || missing+=(pipewire)
[[ -f /usr/lib/ladspa/librnnoise_ladspa.so ]] || missing+=(librnnoise_ladspa.so)
[[ -f /usr/lib/ladspa/lsp-plugins-ladspa.so ]] || missing+=(lsp-plugins-ladspa.so)
if ((${#missing[@]})); then
    printf 'Eksik bağımlılıklar: %s\n' "${missing[*]}" >&2
    if command -v pacman >/dev/null 2>&1; then
        printf 'Arch/CachyOS için (komut otomatik çalıştırılmaz):\n  sudo pacman -S --needed pipewire pipewire-pulse libpulse python python-gobject gtk3 libayatana-appindicator noise-suppression-for-voice lsp-plugins-ladspa ffmpeg\n' >&2
    else
        printf 'Dağıtımınızın paket yöneticisiyle PipeWire, PipeWire-Pulse, Python 3, PyGObject, GTK 3, Ayatana AppIndicator, RNNoise LADSPA, LSP Plugins LADSPA ve FFmpeg (afftdn filtresiyle) kurun.\n' >&2
    fi
    exit 1
fi

if ! ffmpeg -hide_banner -filters 2>/dev/null | grep -q 'afftdn'; then
    fail 'FFmpeg afftdn filtresi bulunamadı; spektral gürültü azaltma kullanılamaz.'
fi

if ! python3 -c 'import gi; gi.require_version("Gtk", "3.0"); gi.require_version("PangoCairo", "1.0"); gi.require_version("AyatanaAppIndicator3", "0.1"); from gi.repository import Gtk, PangoCairo, AyatanaAppIndicator3' >/dev/null 2>&1; then
    fail 'Python GTK/AppIndicator bağları eksik. Dağıtımınıza uygun PyGObject, GTK 3 ve Ayatana AppIndicator paketlerini kurun.'
fi

mkdir -p "$BIN_DIR" "$SYSTEMD_DIR" "$AUTOSTART_DIR"
chmod +x "$HERE/mic-tray" "$HERE/bt-reset"

link_project_file() {
    local name="$1" target="$BIN_DIR/$1"
    if [[ -e "$target" && ! -L "$target" ]]; then
        fail "$target zaten normal bir dosya; korunması için üzerine yazılmadı. Yedekleyip kaldırdıktan sonra yeniden çalıştırın."
    fi
    ln -sfn "$HERE/$name" "$target"
}
link_project_file mic-tray
link_project_file bt-reset

install_config_file() {
    local src="$1" dest="$2"
    if [[ -e "$dest" ]] && ! cmp -s "$src" "$dest"; then
        local backup="$dest.mic-tray-backup"
        if [[ ! -e "$backup" ]]; then
            cp -a "$dest" "$backup"
            printf 'Mevcut dosyanın yedeği: %s\n' "$backup"
        fi
    fi
    install -m 0644 "$src" "$dest"
}

install_config_file "$HERE/systemd/mic-clean.service" "$SERVICE_FILE"
desktop_tmp="$(mktemp)"
trap 'rm -f -- "${desktop_tmp:-}"' EXIT
sed "s|@MIC_TRAY_BIN@|$BIN_DIR/mic-tray|g" "$HERE/autostart/mic-tray.desktop" > "$desktop_tmp"
install_config_file "$desktop_tmp" "$DESKTOP_FILE"
rm -f -- "$desktop_tmp"
trap - EXIT

systemctl --user daemon-reload
systemctl --user enable --now mic-clean.service

# Sway does not universally launch XDG autostart entries. Offer an idempotent
# marked block; do not edit the user's config without consent.
SWAY_CONFIG="$CONFIG_DIR/sway/config"
if [[ -f "$SWAY_CONFIG" ]] && ! grep -Fq "$BIN_DIR/mic-tray" "$SWAY_CONFIG"; then
    if [[ -t 0 ]]; then
        printf '\nSway için otomatik başlangıç satırı ekleyelim mi? [E/h] '
        answer=""
        read -r answer || true
        case "${answer,,}" in
            h|hayir|hayır|n|no) ;;
            *)
                cat >> "$SWAY_CONFIG" <<EOF

# mic-tray: tepsi uygulaması
exec --no-startup-id $BIN_DIR/mic-tray
# /mic-tray
EOF
                printf 'Sway başlangıcı eklendi: %s\n' "$SWAY_CONFIG"
                ;;
        esac
    else
        printf '\nSway otomatik başlangıcı için bu satırı %s dosyasına ekleyin:\n  exec --no-startup-id %s/mic-tray\n' "$SWAY_CONFIG" "$BIN_DIR"
    fi
fi

printf '\nmic-tray kuruldu. Oturumu kapatıp açın veya şimdi çalıştırın:\n  %s/mic-tray\n' "$BIN_DIR"
printf 'Kaldırmak için proje dizininde ./uninstall.sh çalıştırın.\n'
