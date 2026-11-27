#!/bin/bash
# mic-tray kurulum betiği — dosyaları yerlerine bağlar.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="$HOME/.local/bin"
SYSTEMD="$HOME/.config/systemd/user"
AUTOSTART="$HOME/.config/autostart"

mkdir -p "$BIN" "$SYSTEMD" "$AUTOSTART"

# çalıştırılabilirler: repo'daki dosyaya sembolik bağ (düzenleyince hemen geçerli)
ln -sf "$HERE/mic-tray" "$BIN/mic-tray"
ln -sf "$HERE/bt-reset" "$BIN/bt-reset"
chmod +x "$HERE/mic-tray" "$HERE/bt-reset"

cp "$HERE/systemd/mic-clean.service" "$SYSTEMD/mic-clean.service"
cp "$HERE/autostart/mic-tray.desktop" "$AUTOSTART/mic-tray.desktop"

systemctl --user daemon-reload
systemctl --user enable --now mic-clean.service

echo "Kuruldu."
echo "Sway otomatik başlatma için ~/.config/sway/config içinde şu satır olmalı:"
echo "  exec --no-startup-id $BIN/mic-tray"
