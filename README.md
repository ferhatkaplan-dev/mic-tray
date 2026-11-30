# mic-tray

Basit bir mikrofon gürültü temizleme ve EQ tepsi uygulaması. PipeWire üzerinde
çalışır; arayüz GTK 3 + Ayatana AppIndicator kullanır. İlk hedef Linux ortamı
systemd --user, PipeWire ve Sway'dir. Kurulum betiği Arch/CachyOS için bağımlılık
kontrolü ve paket ipucu verir; diğer dağıtımlarda paketleri elle kurmanız gerekir.

MIT lisanslıdır.

## Özellikler

- **RNNoise + spektral gürültü azaltma** — 3 saniyelik ortam sessizliğinden 15 bantlı
  bir gürültü profili öğrenir; bu profili konuşma sırasında da sürekli bastırır.
  Gürültü kapısı değildir: konuşma aralarını bekleyip açılıp kapanmaz.
- **Limiter** — LSP mono limiter, EQ ve kalibrasyon kazancından sonra; tepe seviyesi −1 dBFS'te tutulur.
- **Konuşarak seviye ayarı** — sessizlik tabanı ve konuşma tepelerini ölçüp gain'i güvenli headroom ile otomatik ayarlar.
- **Canlı seviye göstergesi** — işlenmiş çıkışın RMS ve tepe seviyesini dBFS olarak gösterir; kayıt diske alınmaz.
- **HushMic** — isteğe bağlı, ayrıca kurulması gereken yüksek kaliteli motor.
- **Ham mikrofon** — temizleme kapalı.
- Tepsi menüsünden mikrofon seçimi; otomatik varsayılanı takip etme veya cihazı sabitleme.
- **IntelliPAN tarzı renk paneli** — noktayı sürükleyerek Bas ve Tiz ayarı; Orta otomatik dengelenir.
- Hazır EQ ayarları ve gelişmiş 3 bant slider'ları.
- İşlenmiş mikrofonu dinleme seçeneği (feedback riskine karşı kulaklık önerilir).

EQ yalnızca temizleme modunda etkindir. PipeWire zinciri EQ değişikliğinde yeniden
başlar; kısa bir mikrofon kesintisi olabilir.

Sinyal sırası (ortam profili açıkken): ham mikrofon → `ffmpeg afftdn` (15 bantlı
profil) → `mic.denoise` sanal kaynağı → high-pass → RNNoise → EQ → kalibrasyon
kazancı → limiter → `mic.clean`. Profil yoksa veya gürültü azaltma kapalıysa
zincir doğrudan ham mikrofonu kullanır. Limiter tepeyi −1 dBFS'e sınırlar ve
yaklaşık 5 ms gecikme ekler. Spektral aşama tamponlara bağlı olarak yaklaşık
100–200 ms ek gecikme oluşturabilir; canlı izleme ve düşük gecikmeli görüşmelerde
fark edilebilir. Gecikme önemliyse gürültü azaltmayı kapatabilirsiniz.

Kalibrasyon, **işlenmiş `mic.clean` çıkışını** önce 1,5 saniye sessizlik ve ardından
6 saniye konuşma boyunca ölçer. Sessizlik oda gürültüsünü ayırt eder; konuşmanın
20 ms bloklarındaki 95. yüzdelik tepesine yaklaşık 6 dB pay bırakacak gain seçilir.
Bu sabit bir RMS hedefi değildir: amaç limiter'ı sürekli çalıştırmadan sesi mümkün
olduğunca yükseltmektir. Oda gürültüsü ile konuşma yeterince ayrışmıyorsa kalibrasyon
uyarı verir. Gain ±12 dB ile sınırlıdır. Örnek geçici dosyaya yazılır ve bitince silinir.

## Gereksinimler

- Linux, kullanıcı oturumu açıkken çalışan **PipeWire** ve **systemd --user**
- Python 3, PyGObject, GTK 3, PangoCairo ve Ayatana AppIndicator 0.1 bağları
- PipeWire-Pulse (`pactl`), `pw-link`, `pw-record`, `pw-cat`
- **FFmpeg** (`afftdn` filtresiyle); profil tabanlı spektral temizleme için gerekir
- RNNoise LADSPA eklentisi: `/usr/lib/ladspa/librnnoise_ladspa.so`
- LSP Plugins LADSPA: `/usr/lib/ladspa/lsp-plugins-ladspa.so`
- Sway tepsi simgesi için Waybar veya StatusNotifierWatcher sağlayan başka bir panel

Arch Linux / CachyOS için önerilen bağımlılık kurulumu:

```bash
sudo pacman -S --needed pipewire pipewire-pulse libpulse python python-gobject gtk3 libayatana-appindicator noise-suppression-for-voice lsp-plugins-ladspa ffmpeg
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
profilin sıfıra yakın ya da hatalı düşük görünmesine yol açmaz. Profil 15 bantlık
göreli gürültü şekli olarak saklanır (`profile_version: 3`). Önceki sürümde
öğrenilmiş bir profil varsa yeniden öğrenin; eski profil geçersiz sayılır.

Öğrenme bitince uygulama ortam tabanını dBFS olarak gösterir ve spektral gürültü
azaltmayı açar. Aynı penceredeki onay kutusuyla kapatıp açabilir, güç listesinden
seviyeyi seçebilirsiniz:

- **Hafif** — `nr=6`, taban payı 8 dB; en doğal, yaklaşık 6–8 dB bastırma.
- **Dengeli** — `nr=12`, taban payı 10 dB; varsayılan, yaklaşık 12 dB bastırma.
- **Güçlü** — `nr=24`, taban payı 12 dB; yaklaşık 20–24 dB bastırma, aşırı ayarda
  konuşmada renklenme olabilir.

Bu aşama, öğrenilen ortam gürültüsünü **konuşma sırasında da** spektral olarak
çıkarır. Gürültü kapısı gibi konuşma aralarını bekleyip açılıp kapanmaz. RNNoise
ek olarak konuşma dışı sesleri ve artıkları temizler. Mikrofonu, mesafeyi veya
ortamı değiştirdiğinizde profili yeniden öğrenin; eski profil yeni koşullarda
çok agresif veya çok zayıf kalabilir.

Spektral aşama tamponlara bağlı olarak yaklaşık 100–200 ms gecikme ekleyebilir.
Canlı izleme veya çok düşük gecikme gereken kullanımda gürültü azaltmayı kapatın;
RNNoise modu daha düşük gecikmeyle çalışır.

Durum ve teşhis:

```bash
~/.local/bin/mic-tray --dump
systemctl --user status mic-clean.service
journalctl --user -u mic-clean.service -n 50
pactl list sources short
```

Ayarlar `~/.config/mic-tray/config.json`, üretilen PipeWire zinciri
`~/.config/pipewire/mic-clean.conf` içindedir. Spektral temizleme günlüğü
`~/.local/state/mic-tray/denoise.log` dosyasına yazılır. `mic.denoise` ve
`mic.denoise.sink` uygulamanın iç sanal kaynak/sink adlarıdır; bunları mikrofon
olarak seçmeyin, uygulama `mic.clean` çıkışını kullanır.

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
- Spektral gürültü azaltma çalışmıyor: `ffmpeg -filters | grep afftdn` ile
  filtrenin kurulu olduğunu doğrulayın. `~/.local/state/mic-tray/denoise.log`
  son satırlarına ve `pactl list short modules` çıktısında `mic.denoise`
  modüllerine bakın. Gerekirse pencereyi kapatıp gürültü azaltmayı yeniden açın.
- Profil v2 (eski sürüm) ise geçersizdir; **Sessizliği öğren** ile yeni 15 bantlı
  profili oluşturun. Profil `config.json` içindeki `noise` alanında, açma/kapama
  ve güç `denoise` alanında tutulur; eski `gate` alanı yok sayılır.
- `mic.clean` varsayılan kaynak olmuyorsa birkaç saniye bekleyin; uygulama
  düğüm hazır olduğunda varsayılanı kendisi ayarlar. Elle denemek için:
  `pactl set-default-source mic.clean`.
- Spektral aşama yaklaşık 100 ms gecikme ekler. Canlı izlemede rahatsız ediyorsa
  gürültü azaltmayı kapatın; RNNoise modu daha düşük gecikmeyle çalışır.

HushMic/DPDFNet2 ayrı bir kurulumdur; yüklenmemişse HushMic modu kullanılamaz.
