# mic-tray

Basit bir mikrofon gürültü temizleme ve EQ tepsi uygulaması. PipeWire üzerinde
çalışır; arayüz GTK 3 + Ayatana AppIndicator kullanır. İlk hedef Linux ortamı
systemd --user, PipeWire ve Sway'dir. Kurulum betiği Arch/CachyOS için bağımlılık
kontrolü ve paket ipucu verir; diğer dağıtımlarda paketleri elle kurmanız gerekir.

MIT lisanslıdır.

## Özellikler

- **RNNoise temizleme** — düşük CPU kullanımı hedefleyen varsayılan mod.
- **Limiter** — LSP mono limiter, EQ ve kalibrasyon kazancından sonra; tepe seviyesi −1 dBFS'te tutulur.
- **Konuşarak seviye ayarı** — sessizlik tabanı ve konuşma tepelerini ölçüp gain'i güvenli headroom ile otomatik ayarlar.
- **Canlı seviye göstergesi** — işlenmiş çıkışın RMS ve tepe seviyesini dBFS olarak gösterir; kayıt diske alınmaz.
- **Ortam profili ve gürültü kapısı** — 3 saniyelik sessizliği dinleyip ortam tabanını öğrenir; konuşma aralarındaki artık gürültüyü bu tabana göre bastırır.
- **HushMic** — isteğe bağlı, ayrıca kurulması gereken yüksek kaliteli motor.
- **Ham mikrofon** — temizleme kapalı.
- Tepsi menüsünden mikrofon seçimi; otomatik varsayılanı takip etme veya cihazı sabitleme.
- **IntelliPAN tarzı renk paneli** — noktayı sürükleyerek Bas ve Tiz ayarı; Orta otomatik dengelenir.
- Hazır EQ ayarları ve gelişmiş 3 bant slider'ları.
- İşlenmiş mikrofonu dinleme seçeneği (feedback riskine karşı kulaklık önerilir).

EQ yalnızca RNNoise modunda etkindir. PipeWire zinciri EQ değişikliğinde yeniden
başlar; kısa bir mikrofon kesintisi olabilir.

Sinyal sırası: high-pass → RNNoise → EQ → ortam gürültü kapısı → kalibrasyon
kazancı → limiter. Kapı yalnızca öğrenilmiş bir ortam profili varken ve açıksa
zincire eklenir; profilsiz durumda sinyal doğrudan limiter'a gider.
Limiter tepeyi −1 dBFS'e sınırlar ve yaklaşık 5 ms gecikme ekler. Kalibrasyon,
**işlenmiş `mic.clean` çıkışını** önce 1,5 saniye sessizlik ve ardından 6 saniye
konuşma boyunca ölçer. Sessizlik oda gürültüsünü ayırt eder; konuşmanın 20 ms
bloklarındaki 95. yüzdelik tepesine yaklaşık 6 dB pay bırakacak gain seçilir.
Bu sabit bir RMS hedefi değildir: amaç limiter'ı sürekli çalıştırmadan sesi mümkün
olduğunca yükseltmektir. Oda gürültüsü ile konuşma yeterince ayrışmıyorsa kalibrasyon
uyarı verir. Gain ±12 dB ile sınırlıdır. Örnek geçici dosyaya yazılır ve bitince silinir.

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

Pencerede **Canlı göstergeyi aç** ile konuşma seviyesini gerçek zamanlı görebilirsiniz.
Kalibrasyon için **Ses seviyesini ayarla (~8 sn)** düğmesine basın; ilk 1,5 saniye
sessiz kalın, ardından aşağıdaki metni doğal ses ve günlük mikrofon mesafenizle okuyun:

> Bugün kısa bir deneme kaydı yapıyorum. Normal konuşma hızımı ve sesimi koruyorum.
> Her cümleyi doğal biçimde tamamlıyor, kelimeleri açıkça söylüyorum. Şimdi bir an
> durup tekrar konuşmaya devam ediyorum.

Kalibrasyon yalnızca RNNoise/`mic.clean` modu açıkken yapılır. Canlı gösterge
RMS (ortalama seviye) ve tepe dBFS değerini gösterir; “limiter devrede olabilir”
uyarısı geliyorsa konuşma tepeleri limiter tavanına yaklaşıyordur.

### Ortam gürültüsünü öğrenme

Önce **Gürültü temizleme (stabil)** modunu açın. Ardından tepsi menüsünden
**Ortam gürültüsü…** penceresini açıp **Sessizliği öğren (3 sn)** düğmesine basın
ve 3 saniye boyunca konuşmayın. Fan, klima ve benzeri sesler normal çalışırken ölçüm yapılmalıdır;
mikrofonu normal kullanım konumunda bırakın. Kayıt sırasında konuşma veya ani bir
ses algılanırsa öğrenme reddedilir ve tekrar denenir.

Profil, RNNoise uygulanmış `mic.clean` çıkışından değil, zinciri besleyen ham
mikrofon kaynağından ölçülür. Böylece RNNoise'ın sessizlikte bastırdığı gürültü
profilin sıfıra yakın ya da hatalı düşük görünmesine yol açmaz.
Profil formatı değiştiği için önceki sürümde öğrenilmiş bir profil varsa yeniden
öğrenin.

Öğrenme bitince uygulama ortam tabanını dBFS olarak gösterir ve gürültü kapısını
açar. Aynı penceredeki onay kutusuyla kapatıp açabilir, güç listesinden seviyeyi
seçebilirsiniz:

- **Hafif** — eşik tabandan 14 dB yukarıda, bastırma −12 dB; konuşmaya en az dokunur.
- **Dengeli** — 10 dB pay, −20 dB bastırma; varsayılan.
- **Güçlü** — 6 dB pay, −32 dB bastırma; sessiz ortamlarda daha temiz ama çok
  alçak sesli konuşmayı kesebilir.

Kapı, konuşma **aralarındaki** artık gürültüyü azaltır. Konuşma sırasındaki
gürültüyü ise RNNoise bastırır; ikisi birlikte çalışır. Kapı tek başına bozuk kablo,
kırpılma veya çok gürültülü ortamdaki konuşmayı temizleyemez. Mikrofonu, mesafeyi
veya ortamı değiştirdiğinizde profili yeniden öğrenin; eski profil yeni koşullarda
çok agresif veya çok zayıf kalabilir.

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
- Gürültü kapısı çalışmıyor: önce **Sessizliği öğren** ile profil oluşturun.
  Profil `~/.config/mic-tray/config.json` içindeki `noise` alanında, kapı ayarı
  `gate` alanında tutulur. Öğrenme sırasında servis kısa süre yeniden başlar.
- Kapı konuşmanın başını kesiyorsa gücü **Hafif** yapın veya profili daha sessiz
  bir anda yeniden öğrenin.

HushMic/DPDFNet2 ayrı bir kurulumdur; yüklenmemişse HushMic modu kullanılamaz.
