# mic-tray

Basit bir mikrofon gürültü temizleme ve EQ tepsi uygulaması. PipeWire üzerinde
çalışır; arayüz GTK 3 + Ayatana AppIndicator kullanır. İlk hedef Linux ortamı
systemd --user, PipeWire ve Sway'dir. Kurulum betiği Arch/CachyOS için bağımlılık
kontrolü ve paket ipucu verir; diğer dağıtımlarda paketleri elle kurmanız gerekir.

MIT lisanslıdır.

## Özellikler

- **RNNoise temizleme** — düşük CPU kullanımı hedefleyen varsayılan mod.
- **Limiter** — LSP mono limiter, EQ ve kalibrasyon kazancından sonra; tepe seviyesi −1 dBFS'te tutulur.
- **Konuşarak seviye ayarı** — beş saniyelik mikrofon örneğindeki konuşmayı ölçüp giriş kazancını ayarlar.
- **HushMic** — isteğe bağlı, ayrıca kurulması gereken yüksek kaliteli motor.
- **Ham mikrofon** — temizleme kapalı.
- Tepsi menüsünden mikrofon seçimi; otomatik varsayılanı takip etme veya cihazı sabitleme.
- **IntelliPAN tarzı renk paneli** — noktayı sürükleyerek Bas ve Tiz ayarı; Orta otomatik dengelenir.
- Hazır EQ ayarları ve gelişmiş 3 bant slider'ları.
- İşlenmiş mikrofonu dinleme seçeneği (feedback riskine karşı kulaklık önerilir).

EQ yalnızca RNNoise modunda etkindir. PipeWire zinciri EQ değişikliğinde yeniden
başlar; kısa bir mikrofon kesintisi olabilir.

Sinyal sırası: high-pass → RNNoise → EQ → kalibrasyon kazancı → limiter.
Limiter tepeyi −1 dBFS'e sınırlar ve yaklaşık 5 ms gecikme ekler. Konuşarak seviye
ayarı, **işlenmiş `mic.clean` çıkışını** beş saniye ölçer; mevcut gain hesaba katılır
ve aktif konuşma bloklarının RMS seviyesi −20 dBFS hedefine yaklaştırılır. Kazanç
±12 dB ile sınırlıdır. Geçici kayıt işlem bitince silinir; normal sesle konuşun.

## Gereksinimler

- Linux, kullanıcı oturumu açıkken çalışan **PipeWire** ve **systemd --user**
- Python 3, PyGObject, GTK 3, PangoCairo ve Ayatana AppIndicator 0.1 bağları
- PipeWire-Pulse (`pactl`), `pw-link`, `pw-record`
- RNNoise LADSPA eklentisi: `/usr/lib/ladspa/librnnoise_ladspa.so`
- LSP Plugins LADSPA: `/usr/lib/ladspa/lsp-plugins-ladspa.so`
- Sway tepsi simgesi için Waybar veya StatusNotifierWatcher sağlayan başka bir panel

Arch Linux / CachyOS için önerilen bağımlılık kurulumu:

```bash
sudo pacman -S --needed pipewire pipewire-pulse libpulse python python-gobject gtk3 libayatana-appindicator noise-suppression-for-voice lsp-plugins-ladspa
```

Dağıtım paketlerinin adları veya LADSPA eklentilerinin yolları farklı olabilir.
`./install.sh` eksikleri kontrol eder; paket kurmaz ve `sudo` çalıştırmaz.

## Kurulum

1. Gereksinimleri kurun.
2. Depoyu kalıcı tutacağınız bir yere klonlayın ve kurulum betiğini çalıştırın:

   ```bash
   git clone https://github.com/ferhatkaplan-dev/mic-tray.git
   cd mic-tray
   ./install.sh
   ```

   Betik kullanıcı dizininize (`~/.local/bin` ve `~/.config`) kurar, gerekli
   dosyaları kontrol eder ve systemd kullanıcı servisini etkinleştirir. Var olan
   service/desktop dosyası farklıysa önce `.mic-tray-backup` yedeği oluşturur.
   Sway config değişikliği etkileşimli kurulumda sorulur; etkileşimsiz kurulum
   yalnızca eklenecek satırı gösterir. Betik `sudo` istemez.

3. Sway yapılandırmasına tepsi uygulamasını başlatma satırı eklemek için
   kurulum betiği izin ister. Atladıysanız `~/.config/sway/config` içine ekleyin:

   ```conf
   exec --no-startup-id ~/.local/bin/mic-tray
   ```

4. Sway'i yeniden yükleyin (`Mod+Shift+c`) veya oturumu kapatıp açın.

Kurulum dosyaları depodaki betiklere sembolik bağlanır; depoyu taşımayın veya
silmeden önce `./uninstall.sh` çalıştırın.

## Kullanım

Tepsi simgesine tıklayarak mod, mikrofon ve EQ seçilir. EQ penceresi:

```text
Ekolayzer → Renk panelini aç…
```

Penceredeki **Ses seviyesi → İşlenmiş sesi ayarla (5 sn)** düğmesine basıp normal
sesinizle birkaç cümle söyleyin. Kalibrasyon yalnızca RNNoise/`mic.clean` modu
açıkken yapılabilir; böylece ölçüm görüşmede kullanılacak işlenmiş sesi temel alır.

Durum ve teşhis:

```bash
~/.local/bin/mic-tray --dump
systemctl --user status mic-clean.service
journalctl --user -u mic-clean.service -n 50
pactl list sources short
```

Ayarlar `~/.config/mic-tray/config.json`, üretilen PipeWire zinciri
`~/.config/pipewire/mic-clean.conf` içindedir.

## Kaldırma

Proje dizininde:

```bash
./uninstall.sh
```

Bu, uygulamanın kendi servis/tepsi entegrasyonunu kaldırır ve installer'ın
yedeklediği dosyaları geri yükler. Kullanıcı EQ ayarlarını ve PipeWire config
dosyasını **silmez**. İsterseniz sonradan elle kaldırabilirsiniz.

## Bluetooth sıfırlama (isteğe bağlı)

`bt-reset` yalnızca Atheros AR3011 USB Bluetooth adaptörünü bulursa müdahale
eder. Bluetooth hizmetini yeniden başlatır; sistem genelinde etkisi vardır ve
bu nedenle isteğe bağlıdır:

```bash
sudo ~/.local/bin/bt-reset
```

## Sorun giderme

- Servis: `systemctl --user status mic-clean.service`
- Günlük: `journalctl --user -u mic-clean.service -n 100 --no-pager`
- PipeWire kaynakları: `pactl list sources short`
- Tepsi görünmüyor: Sway config içindeki `exec` satırını ve Waybar StatusNotifier
  desteğini kontrol edin.
- RNNoise eklentisi bulunamıyor: dağıtımınızda LADSPA eklentisinin paketini ve
  dosya yolunu kontrol edin.

HushMic/DPDFNet2 ayrı bir kurulumdur; yüklenmemişse HushMic modu kullanılamaz.
