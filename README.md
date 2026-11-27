# mic-tray

Linux (PipeWire + Sway) için mikrofon gürültü temizleme tepsi uygulaması.

## Ne yapar?

Üç mod sunar:

| Mod | Motor | Kaynak | Not |
|---|---|---|---|
| Gürültü temizleme (stabil) | RNNoise | `mic.clean` | Hafif (~%10 CPU), kesintisiz |
| Maksimum kalite | HushMic / DPDFNet2 | `hushmic_source` | Ağır (~%70-85 CPU), zayıf CPU'da takılabilir |
| Temizlemesiz | — | ham mikrofon | Filtre yok |

- Tepsi menüsünden mod seçimi
- Mikrofon seçimi: "Otomatik" sistem varsayılanını izler, ya da belirli bir mikrofon kilitlenir
- 3 bantlı basit ekolayzer (Bas / Orta / Tiz) + hazır ayarlar + "kendini dinle"
- Ayarlar `~/.config/mic-tray/config.json` içinde saklanır

## Nasıl çalışır?

`mic-tray`, `~/.config/pipewire/mic-clean.conf` dosyasını üretir ve
`mic-clean.service` (systemd --user) bu dosyayı `pipewire -c mic-clean.conf`
ile çalıştırır. Zincir:

```
donanım mikrofonu → 80 Hz high-pass → RNNoise → bas → orta → tiz → mic.clean
```

## Kurulum

```bash
./install.sh
```

Sonra Sway otomatik başlatma satırını ekleyin (`~/.config/sway/config`):

```
exec --no-startup-id ~/.local/bin/mic-tray
```

## Kullanım

```bash
mic-tray            # tepsi uygulaması
mic-tray --dump     # durum JSON
mic-tray --version
```

## Bluetooth adaptörü

AR3011 adaptörü bazı açılışlarda `Opcode 0x0c03 failed: -110` ile takılıyor.
`bt-reset` betiği adaptörü USB'den yeniden bağlar:

```bash
sudo ~/.local/bin/bt-reset
```

## Sorun giderme

```bash
systemctl --user status mic-clean.service
journalctl --user -u mic-clean.service -n 50
pactl list sources short
```

DeepFilterNet LADSPA bu CPU'da (i5-2410M, AVX yok) gerçek zamanlı çalışmıyor
(RTF 1.0–1.4); bu yüzden varsayılan motor RNNoise.
