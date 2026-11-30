# Particle Up — Action List / Roadmap

Format: `- [ ] [ID] Başlık | label1,label2 | açıklama`
`tools/create_board.py` bu dosyayı okuyup GitHub issue + Project board üretir. Milestone = `##` başlığı.

## M0 - Altyapi ve Pixel-Perfect
- [ ] [M0-01] Godot sürümünü sabitle ve README'ye yaz | infra | Proje 4.4 ile açılmış; ekip ve CI aynı sürümü kullanmalı (.godot-version dosyası).
- [ ] [M0-02] Pixel-perfect proje ayarları | art,infra | 320x180 viewport, stretch=viewport, scale=integer, snap_2d_transforms/vertices, renderer=Compatibility. Bkz. docs/ART_BIBLE.md.
- [ ] [M0-03] Kamerayı lokal yap ve piksele yuvarla | bug,net | player_cam server'dan senkronlanıyor; sadece lokal oyuncuyu takip etsin, zoom=1, pozisyon round().
- [ ] [M0-04] CI: gdformat + gdlint + headless import | infra,ci | .github/workflows/ci.yml; ilk etapta uyarı, sonra zorunlu.
- [ ] [M0-05] CD: tag ile Windows/Linux/macOS export + GitHub Release | infra,ci | export_presets.cfg repoya alınmalı (.gitignore'dan çıkar).
- [ ] [M0-06] Ses dosyalarını yeniden adlandır, kopyaları sil | cleanup | ascii snake_case: sfx_pistol_fire.ogg vb. mp3 yerine ogg.
- [ ] [M0-07] Yazım hatalarını düzelt (picakable, turrent, explotion, healt, Scence) | cleanup | Godot editöründen rename ile (uid'ler korunur).
- [ ] [M0-08] Klasör yapısını hedef mimariye taşı | refactor | docs/ARCHITECTURE.md B bölümü.
- [ ] [M0-09] gdUnit4 kur, ilk testler | infra,test | HealthComponent, WeaponData, StateMachine geçişleri.

## M1 - Kritik Hatalar
- [ ] [M1-01] Join IP_ADDRESS kullanmıyor | bug,net | network_handler.gd create_client("localhost") -> IP_ADDRESS. LAN bağlantısı şu an imkansız.
- [ ] [M1-02] Reload host klavyesinden okunuyor | bug,net | ranged_weapon.gd Input.is_action_just_pressed("reload") -> input sözlüğüne "reload" ekle, server'da uygula.
- [ ] [M1-03] Mermi hasarı bullet_damage kullanmıyor | bug,combat | bullet.gd get_damage(1) sabit; sniper 10 sabit.
- [ ] [M1-04] player_died çift emit | bug | player.gd get_damage + player_dead.enter ikisi de emit ediyor.
- [ ] [M1-05] Ölü kodu temizle | cleanup | mine._apply_damage/kill_instantly, lobby.LEVEL_1, weapon.gd, melee_weapon.gd, loading.tscn kontrolü.
- [ ] [M1-06] Silah spawn randi()%4 sabiti | bug | Gun_Scence.size() kullan.

## M2 - Mimari Refactor
- [ ] [M2-01] WeaponData Resource | refactor,combat | Tüm silah değerleri .tres'e. RangedWeapon tek script, tip bazlı alt sınıf sadece özel davranışta.
- [ ] [M2-02] HealthComponent + Hurtbox + DamageInfo | refactor,combat | is Player/is Covered/is Turret zincirlerini kaldır.
- [ ] [M2-03] EventBus autoload | refactor | UI/ses/VFX sinyalleri tek noktadan.
- [ ] [M2-04] GameMode base + PvPMode | refactor,gameplay | Tab ile round başlatma kaldırılır; geri sayım, tur sonu, skor.
- [ ] [M2-05] Input: unreliable_ordered + redundancy | net | Son 3 input'u seq ile yolla; server tekrarları atar.
- [ ] [M2-06] Client-side prediction + reconciliation | net | Lokal oyuncu hareketi anında; server düzeltmesi yumuşak uygulanır.
- [ ] [M2-07] Mermiyi ağ nesnesi olmaktan çıkar | net,combat | Server shot(origin, angle, seed) olayı yollar; client görsel mermiyi kendisi üretir.
- [ ] [M2-08] SaveManager | refactor | user://save.cfg: tech puanı, açılan yükseltmeler, ustalık.

## M3 - Hareket ve Dovus Hissi
- [ ] [M3-01] Değişken zıplama + jump buffer 0.1 | gameplay | 
- [ ] [M3-02] Tekme | gameplay,combat | 15 hasar + itme, GDD'de var kodda yok.
- [ ] [M3-03] Silah fırlatma hasar + stun | gameplay,combat | 20 hasar, 0.5 sn stun.
- [ ] [M3-04] Slide tackle | gameplay,combat | Kayarak çarpınca yere düşürme.
- [ ] [M3-05] Dive slam stun | gameplay,combat | Tutulan oyuncu yere çarpınca stun.
- [ ] [M3-06] Hit-stop, ekran sarsıntısı, beyaz flash | juice | Piksel tamsayı sarsıntı.
- [ ] [M3-07] Wall-slide / wall-jump | gameplay | Dikey kule için.
- [ ] [M3-08] Gamepad desteği + hafif aim assist | gameplay,input | 
- [ ] [M3-09] Tuş atama ve ayarlar menüsü | ui | 

## M4 - Icerik: Silah, Bomba, Tuzak
- [ ] [M4-01] SMG | content,combat | Enum + sahne + data.
- [ ] [M4-02] RPG (roket atlama) | content,combat | 
- [ ] [M4-03] Melee: bıçak, balta, süpürge | content,combat | 
- [ ] [M4-04] Molotov (yanma alanı) | content,combat | 
- [ ] [M4-05] Flashbang / sticky bomb | content,combat | 
- [ ] [M4-06] Kırılabilir cam (duvar/zemin) | content,level | 
- [ ] [M4-07] Kırılabilir kapı | content,level | Shotgun ustalığı ile ilişkili.
- [ ] [M4-08] Devrilebilir masa siperi | content,level | 
- [ ] [M4-09] Lazer tripwire, spike, crusher, elektrikli zemin | content,level | 
- [ ] [M4-10] Turret 8 yön sprite + lazer nişan uyarısı | content,art | 

## M5 - Art (Pixel)
- [ ] [M5-01] Palet dosyası (32 renk) | art | art/palette.gpl
- [ ] [M5-02] Karakter rig 16x24 + tüm animasyonlar | art | idle, run, jump, land, crouch, slide, dive, lie, kick, hit, death.
- [ ] [M5-03] Palette swap shader (4 takım rengi) | art,tech | 
- [ ] [M5-04] Silah sprite seti + HUD ikonları + muzzle flash | art | 
- [ ] [M5-05] Bomba/atılabilir sprite + patlama 8 kare | art,vfx | 
- [ ] [M5-06] Tuzak sprite seti | art | 
- [ ] [M5-07] Bölge 1 İnşaat: tileset yenile + 4 katman parallax | art,level | 
- [ ] [M5-08] Bölge 2-4 tileset + parallax | art,level | 
- [ ] [M5-09] VFX: toz, kıvılcım, kovan, mermi izi | art,vfx | 
- [ ] [M5-10] UI: font, HUD, menü | art,ui | BoldPixels font mevcut.
- [ ] [M5-11] Aseprite export script + palet doğrulama CI | art,ci | tools/export_art.sh, tools/check_palette.py

## M6 - PvP Modu
- [ ] [M6-01] 3 arena haritası | level | 
- [ ] [M6-02] Tur sistemi + skor tablosu | gameplay,ui | 
- [ ] [M6-03] Yükselen lav/daralan alan | gameplay | 
- [ ] [M6-04] Ölüm sonrası izleyici kamera | gameplay | 
- [ ] [M6-05] Lobi: renk seçimi, hazır durumu, host ayarları | ui,net | 

## M7 - Roguelike Modu
- [ ] [M7-01] Düşman base + AI state machine | gameplay,ai | 
- [ ] [M7-02] Grunt, Rusher, Heavy, Sniper, Drone | content,ai | 
- [ ] [M7-03] Kat sistemi + asansör | gameplay,level | 
- [ ] [M7-04] Respawn hakkı | gameplay | 
- [ ] [M7-05] Tech yükseltme ekranı | gameplay,ui | 
- [ ] [M7-06] Silah ustalığı ağacı | gameplay | 
- [ ] [M7-07] Boss (bölge 1) | content,ai | 
- [ ] [M7-08] Coop (2 oyuncu) | net,gameplay | 

## M8 - Yayin
- [ ] [M8-01] Steam entegrasyonu (GodotSteam lobi) | net,release | 
- [ ] [M8-02] Müzik ve ses mix | audio | 
- [ ] [M8-03] Playtest build + geri bildirim formu | release | 
- [ ] [M8-04] Performans profili | tech | 
