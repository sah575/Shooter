# Particle Up — Art Bible (Pixel-Perfect)

> ✅ Karar · 💡 Öneri · ❓ Açık soru — son güncelleme 2026-11-30
> Çizimleri **Antigravity** yapacak. Bu doküman onun şartnamesidir (§6).
> Claude, çizimleri Godot'ya entegre eder.

---

## 0. Mevcut çizimlerin değerlendirmesi

Tüm sprite'lar tek tek büyütülüp incelendi, renk sayıları ölçüldü.

| Varlık | Boyut | Renk | Değerlendirme | Karar |
|---|---|---|---|---|
| Tileset (inşaat) | 8×8 tile | 17 | Tutarlı palet, okunaklı kiriş/iskele dili. İyi. | **Koru**, harita 1'de kullan, eksik parçaları ekle |
| Arka plan (şehir silüeti) | 576×1470 | 6 | Gün batımı + lacivert silüet, çok iyi derinlik. | **Koru**, diğer haritalar için aynı dilde yenileri |
| Objeler (masa, varil, makine, çalı) | 70×16 | 13 | Stil tutarlı ama küçük ve az kare. | **Elden geçir**: kırılma kareleri, devrilmiş masa |
| Karakterler (kırmızı/yeşil/siyah/mavi) | ~7×15 | 9–11 | Sevimli ama çok küçük: **kafa 4 px**, vuruş bölgesi okunmuyor. Kareler az (idle 2, koşu 2). Siyah karakter koyu arka planda kayboluyor. Mavi karakter ayrı dosyalarda, diğerleri tek sheet; format karışık. | **Baştan çiz** (aşağıda) |
| Silahlar | 6×5 – 14×7 | 2–5 | Silüetler ayırt edilebiliyor ama detay yok. Fırlatılan/yerdeki hali aynı. | **Baştan çiz**, yeni boyda |
| El bombası | 2×3 | 2 | Okunmuyor. | **Baştan çiz** |
| Mayın | 6×2 | 2 | Okunmuyor. | **Baştan çiz** |
| Taret | 16×16 | **46** | Diğer her şey 2–17 renk; bu yumuşatılmış/boyanmış, stil dışı. | **Baştan çiz** |
| HUD | 9×34 can barı, ikonlar | 1 | Tek renk yer tutucu. | **Baştan çiz** |
| Mermi, kovan | 2×1 | 1–2 | Yeterli. | Koru |

**Sonuç:** Çevre stili (tileset + arka plan) iyi; oyunun görsel dili bunun üstüne kurulacak. Oyuncunun sürekli baktığı şeyler (karakter, silah, bomba, tuzak, HUD) baştan çizilmeli. Çizimler kesinlikle iyileşebilir.

---

## 1. Teknik kurallar

| Ayar | Değer | Durum |
|---|---|---|
| İç çözünürlük | 320 × 180 | ✅ (PR #73) |
| Ölçekleme | `viewport` + `integer` | ✅ (PR #73) |
| Doku filtresi | Nearest, mipmap yok | ✅ |
| Piksel yakalama | `snap_2d_transforms/vertices` | ✅ (PR #73) |
| Kamera | Tam piksel konumu | ✅ (PR #73) |
| **Tile boyutu** | **8 × 8** (mevcut tileset böyle; eski dokümandaki 16 px yanlıştı) | ✅ |
| Silah dönüşü | 💡 Silah 0–360° dönüyor; döndürülmüş pixel art kırık görünür. **8 yönlü önceden çizilmiş kare** ya da 5 kare (0°, 22°, 45°, 67°, 90°) + aynalama | 💡 |

---

## 2. Karakter

### 💡 Öneri: büyütülmüş karakter
Vuruş bölgeleri (kafa/gövde/bacak) ✅ karar oldu. Bölgelerin ekranda okunması ve vurulabilmesi için karakter büyümeli.

| | Şimdi | Öneri |
|---|---|---|
| Boy | 15 px | **22 px** (yaklaşık 3 tile) |
| Kafa | 4 px | **6 px** |
| Gövde | ~6 px | **8 px** |
| Bacak | ~5 px | **8 px** |
| Frame | 32×32 | **32×32** (silah ve hareket payı ile) |
| Çarpışma | 6×15 | 8×22 ayakta / 8×14 eğilmiş / 16×8 kayma |

- 180 px ekran yüksekliğinde 8 karakter boyu görünür. Hareket alanı rahat kalır.
- Haritalar zaten yeniden yapılacağı için koridor yükseklikleri buna göre tasarlanır.

### Animasyon listesi (Aseprite tag adları = Godot animasyon adları)

| Tag | Kare | FPS | Not |
|---|---|---|---|
| `idle` | 4 | 6 | nefes |
| `run` | 8 | 12 | |
| `jump_up` / `jump_fall` | 1 / 2 | — | |
| `land` | 2 | 15 | ezilme |
| `crouch` | 2 | 10 | girişte 1 kare geçiş |
| `crouch_walk` | 4 | 8 | havalandırma kanalları için |
| `slide` | 2 | 10 | |
| `dive` | 3 | 12 | |
| `lie` / `get_up` | 1 / 3 | 10 | |
| `kick` | 3 | 15 | |
| `throw` | 3 | 15 | silah/bomba fırlatma |
| `hit_head` / `hit_body` / `hit_leg` | 1 / 1 / 1 | — | bölgeye göre farklı sarsılma |
| `death` | 5 | 10 | |
| `held` | 1 | — | atılmayla tutulan |

- **Silah karakterin kolunda değil, ayrı sprite.** Karakterde silah tutan el pozu var; silah sprite'ı ele oturur. Böylece her silah için animasyon çizilmez.
- **Renkler:** Tek gri tonlu sheet çizilir, oyuncu renkleri palette-swap shader ile verilir.
  - 💡 4 renk: kırmızı, mavi, yeşil, **sarı**. Siyah yerine sarı, çünkü siyah koyu arka planda kayboluyor.
  - Kafa bandı / atkı gibi bir **renk taşıyıcı bölge** olsun; gizlenmede dış çizgi de bu renkte olur.

### ❓ Açık soru
- Karakter kimliği: aynı adamın renk varyantları mı, yoksa 4 farklı karakter (farklı saç/kıyafet, aynı vuruş kutusu) mı?

---

## 3. Palet
- 💡 Mevcut tileset (17 renk) ve arka plan (6 renk) **temel palet** olarak alınır.
- Üzerine karakter, efekt ve UI renkleri eklenir; toplam **en fazla 32 renk**. Dosya: `art/palette.gpl`.
- Kural: Arka planda kullanılan renk oyuncu, mermi ya da tehlike üzerinde kullanılmaz.
- Oyuncu ve tehlikeler en yüksek kontrastta olur.
- **Sis/gizlenme:** Kendi karakterin %50 saydam ve renk taşıyıcı bölge renginde 1 px dış çizgili görünür.

---

## 4. Varlık listesi (PvP v1)

Öncelik sırasıyla. Boyutlar piksel cinsinden.

| Öncelik | Kategori | Varlıklar |
|---|---|---|
| P0 | Karakter | §2'deki tüm animasyonlar (gri ton, palette-swap) |
| P0 | Silahlar (elde + yerde + HUD ikonu) | pistol, revolver, smg, autogun, shotgun, sniper, rpg, bıçak, sopa. Elde: 8–20 px uzunluk |
| P0 | Atılabilirler | el bombası (4×4), sis bombası, flaş, molotof, yapışkan, decoy. Her biri: yerde, havada (dönen 4 kare), patlama/etki |
| P0 | VFX | namlu ışığı (3 kare), mermi izi, kovan, kan (kafa/gövde ayrı), kıvılcım, toz, patlama (8 kare), **sis bulutu** (döngü + dağılma), flaş beyazlığı |
| P1 | Tuzaklar | mayın (LED'li 2 kare), taret (taban + 8 yön namlu), lazer, diken, pres, elektrikli zemin, kırılan platform, patlayıcı varil |
| P1 | Siper | varil (sağlam/hasarlı/kırık), sandık, masa (dik/devrik/kırık), cam (3 hasar seviyesi), çalılık (girince hışırtı 3 kare) |
| P1 | HUD | can (kafa/gövde/bacak hasar göstergesi), mermi, bomba slotu, skor, tur sayacı, oda kodu ekranı |
| P2 | Haritalar | 5 tema: inşaat (var), ofis, laboratuvar, gece çatısı, liman deposu. Her biri tileset + 3–4 katman parallax |
| P2 | Menü | logo, ana menü, lobi, skor ekranı |

---

## 5. Üretim hattı

```
Antigravity (Aseprite)
  └─ art/source/<kategori>/<ad>.aseprite   (katmanlı, tag'li kaynak)
        │  aseprite -b --sheet --data (tools/export_art.sh)
        ▼
  art/export/<kategori>/<ad>.png + <ad>.json
        │  Claude: import + SpriteFrames üretimi
        ▼
  Godot sahneleri
```

**Klasör ve adlandırma:**
- `snake_case`, ASCII.
- Örnekler: `art/source/characters/player_base.aseprite`, `art/source/weapons/revolver.aseprite`.

**Kontrol:** Palet dışı renk ya da yanlış boyut CI'da yakalanır (`tools/check_art.py`, yazılacak).

---

## 6. Antigravity ile çalışma şekli
Claude ile Antigravity doğrudan konuşamaz. Bağlantı **repo üzerinden** kurulur:

| Dosya | Kim yazar | İçerik |
|---|---|---|
| `docs/ART_BIBLE.md` (bu dosya) | Claude + kullanıcı | Kurallar ve varlık listesi |
| `docs/art/REQUESTS.md` | Claude | Sıradaki çizim istekleri. Her biri: ID, boyut, tag'ler, referans, kabul kriteri |
| `docs/art/HANDOFF.md` | Antigravity | Teslim edilenler, sorular, sapmalar |
| `art/source`, `art/export` | Antigravity | Çizimler |

**Akış:**
1. Claude `REQUESTS.md`'ye bir istek ekler.
2. Antigravity ayrı bir dalda (`art/<id>`) çizer, export eder, `HANDOFF.md`'ye not düşer ve PR açar.
3. Claude PR'ı inceler: boyut, palet, tag'ler. Oyuna entegre eder ve oyun içi ekran görüntüsünü PR'a ekler.
4. Kullanıcı onaylar ve merge eder.

**Kural:** Antigravity `scripts/` ve `scenes/`'e dokunmaz; Claude da `art/source`'a dokunmaz. Çakışma olmaz.
