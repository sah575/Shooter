# Particle Up — Art Bible (Pixel-Perfect)

## 1. Teknik kurallar (pazarlıksız)

| Ayar | Değer | Neden |
|---|---|---|
| İç çözünürlük | **320 × 180** | 1920×1080'e tam 6×, 1280×720'ye 4×, 2560×1440'a 8× ölçeklenir |
| `display/window/stretch/mode` | `viewport` | Oyun 320×180'de render edilir, sonra büyütülür → alt-piksel yok |
| `display/window/stretch/scale_mode` | `integer` | Ara ölçekte bulanıklık/yamuk piksel olmaz (siyah kenar kabul) |
| `rendering/textures/canvas_textures/default_texture_filter` | `Nearest` | (zaten var) |
| `rendering/2d/snap/snap_2d_transforms_to_pixel` | `true` | Sprite'lar tam piksele oturur |
| `rendering/2d/snap/snap_2d_vertices_to_pixel` | `true` | |
| Renderer | `Compatibility` (veya `Mobile`) | 2D için Forward+ gereksiz; daha geniş donanım desteği |
| Kamera | `Camera2D.zoom = 1`, `position_smoothing` kapalı, kendi smoothing'imiz `round()` ile | Kamera alt-pikselde durursa tüm dünya titrer |
| Rotasyon | Silah sprite'ı döndürmek yerine **8 yön** önceden çizilmiş kare (veya `rotation` + shader'sız kabul) | Döndürülmüş pixel art "kırık" görünür |

> Not: Şu an viewport 1920×1080 + kamera zoom 6 kullanılıyor. Görüş alanı yine 320×180 ama render 1080p'de yapıldığı için
> döndürülen silahlar, partiküller ve kamera lerp'ü alt-piksel üretir. Yukarıdaki ayarlarla düzelir.

## 2. Ölçek ve grid

- **1 metre = 16 px**, tile = **16×16**.
- Karakter: **16×24 px** gövde (şu an ~8×16; okunabilirlik için büyütülmesi öneriliyor). Frame kutusu 32×32.
- Silah (elde): 6–16 px uzunluk. Mermi: 2×1. Kovan: 2×1. Bomba: 4×4.
- Tüm offset'ler / pivot'lar **tamsayı** piksel.

## 3. Palet

Tek, sabit palet: **32 renk** (öneri: *Resurrect 64*'ten seçilmiş alt küme veya kendi paletimiz).
- Arka plan: düşük kontrast, soğuk tonlar (lacivert/mor) — şu anki şehir silüeti bunu iyi yapıyor.
- Oynanabilir zemin/platform: orta kontrast, sıcak (bordo/turuncu — mevcut tileset).
- **Oyuncu ve tehlikeler: en yüksek kontrast + doygun renk.** Takım renkleri: kırmızı, mavi, yeşil, sarı (siyah yerine sarı — siyah karakter koyu arka planda kayboluyor).
- Kural: Arka planda kullanılan bir renk, oyuncu/mermi/tehlike üzerinde kullanılmaz.
- Palet dosyası: `art/palette.gpl` (Aseprite + Godot ikisi de okuyabilir).

## 4. Asset listesi

### Karakterler (her renk için aynı rig, palette swap)
| Animasyon | Kare | FPS | Not |
|---|---|---|---|
| idle | 4 | 6 | nefes |
| run | 6–8 | 12 | |
| jump_up / jump_peak / fall | 1/1/2 | — | |
| land | 2 | 15 | squash |
| crouch | 1–2 | — | |
| slide | 2 | 10 | toz partikülü |
| dive | 3 | 12 | |
| lie_down / get_up | 2 / 3 | 10 | |
| kick | 3 | 15 | |
| hit (flinch) | 1 | — | beyaz flash shader |
| death | 5 | 10 | |
| held (dive ile tutulan) | 1 | — | |

> Palette swap: tek bir gri tonlu sheet + `palette_swap.gdshader` → 4 renk, kod ile yeni renk eklenebilir.
> Mevcut `red/green/black_sheet.png` ve `blue/*.png` farklı formatta; tek formata (Aseprite tag'li sheet) taşınmalı.

### Düşmanlar (Roguelike)
| Düşman | Davranış | Boyut |
|---|---|---|
| Grunt | devriye, görünce pistol ile ateş | 16×24 |
| Rusher | koşarak gelir, tekme | 16×24 |
| Heavy | kask (pistol "precise shot" kırar), shotgun | 20×26 |
| Sniper | uzaktan lazer nişan → 1 sn sonra ateş | 16×24 |
| Drone | uçar, alçalarak bomba bırakır | 12×10 |
| Boss (kat sonu) | 3 fazlı | 48×48 |

### Silahlar
Pistol, Shotgun, Autogun, SMG, Sniper, RPG, Chainsaw; Melee: Knife, Axe, Broom. Her biri: dünya sprite'ı (yerde), el sprite'ı, HUD ikonu, muzzle flash (2–3 kare), kovan.

### Atılabilirler
Grenade (yanıp sönen fitil, 3 kare), Molotov (şişe + yanma alanı 4 kare loop), Flashbang, Sticky bomb.

### Tuzaklar / Tehlikeler
Mine (yanıp sönen LED), Turret (taban + döner namlu, 8 yön), Laser tripwire, Spike, Crusher (ezici pres), Electric floor, Explosive barrel, Breakable glass (3 hasar seviyesi + kırılma partikülü), Door (shotgun ile kırılır), Flip table.

### Arka planlar (parallax, her bölge için 3–4 katman)
| Bölge | Tema |
|---|---|
| 1. İnşaat (mevcut) | gün batımı şehir silüeti, vinçler |
| 2. Ofis kuleleri | cam, masalar, asansör |
| 3. Laboratuvar | neon, tüpler, lazerler |
| 4. Çatı | rüzgar, helikopter, yağmur |

Her katman 320 px genişliğin katı ve **yatayda tile'lanabilir** olmalı.

### VFX
Muzzle flash, mermi izi, kovan, kan/kıvılcım (vurulan yüzeye göre), toz (slide/land), patlama (8 kare), ekran sarsıntısı (piksel tamsayı), hit-stop (2–4 frame).

## 5. Üretim hattı

```
Aseprite (.aseprite, tag'li animasyon) ──CLI export──▶ art/export/*.png + *.json
                                                     │
                                                     ▼
                               Godot import (Nearest, mipmaps kapalı) ──▶ SpriteFrames
```
- Kaynak `.aseprite` dosyaları repoda tutulur (`art/source/`).
- `tools/export_art.sh` Aseprite CLI ile hepsini export eder (`aseprite -b file.aseprite --sheet ... --data ...`).
- CI'da import kontrolü: tüm `.png` boyutları tile'ın katı mı, palet dışı renk var mı (Python script).
