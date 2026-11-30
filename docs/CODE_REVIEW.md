# Kod İncelemesi — 2026-11-30

**Kapsam:** `main` ve açık PR'lar (#72 M1 hataları, #73 pixel-perfect).
- Satır numaraları `main`'e göredir.
- PR #72 ve #73'te düzeltilmiş olanlar ayrıca işaretlenmiştir.

**Doğrulama:**
- 🧪 işaretli bulgular Godot 4.7.2'de küçük testlerle **doğrulandı**.
- Diğerleri kodu ve sahne ayarlarını okuyarak tespit edildi.
- Şüphelenilen ama test edince **yanlış çıkan** bir madde rapordan çıkarıldı: raycast `exclude`'a düğüm verilmesi sorun değil, Godot düğümü RID'ye çeviriyor.

---

## 1. Kritik: oyunu bozan hatalar

| # | Nerede | Sorun | Sonuç |
|---|---|---|---|
| K1 🧪 | `scripts/pickable/picakable_gun.gd:24` | Silah alınınca sadece `visible = false` yapılıyor. Fizik gövdesi yerde **görünmez olarak** duruyor. | Görünmez silah mermileri durduruyor (mermi `PickableGun`'a çarpıp yok oluyor), itilebiliyor, yolu tıkıyor. Oyuncu alıp gittikten sonra o noktada görünmez bir kalkan kalıyor. |
| K2 🧪 | `scripts/weapon/mine.gd:94`, `scripts/throwable/throwable.gd:151` | Patlama partikülünü silen kod `await` sonrası çalışıyor, ama nesne o sırada zaten `queue_free` edilmiş. Fonksiyon hiç geri dönmüyor. | Her patlamada bir `GPUParticles2D` düğümü sahnede **sonsuza kadar** kalıyor. Uzun maçlarda birikir. |
| K3 | `scripts/throwable/throwable.gd:6` | Elde tutulan bomba gizlenirken `pickup_layer_bit = 1` kapatılıyor, ama bomba 4. katmanda (`collision_layer = 8`). | Eldeki bomba görünmez ama yerinde fiziksel olarak duruyor; mermileri yutuyor (K1'in aynısı). |
| K4 | `scenes/test/shell.tscn`, `scripts/weapon/bullet.gd:21` | Mermi maskesi 3. katmanı (kovanlar) ve 4. katmanı (yerdeki silah/bomba) içeriyor. | Shotgun ve autogun'un **kendi fırlattığı kovan** mermiyi durdurabiliyor. Yerdeki her silah ve bomba siper gibi davranıyor. |
| K5 | `scripts/Player/player_dive.gd:12` + `player.tscn` `DiveHoldArea` | Atılma sırasında açılan tutma alanı 1. katmanda, mermiler de alanlarla çarpışıyor. | **Atılan oyuncuya mermi işlemiyor**: mermi önce alana çarpıp yok oluyor, oyuncu hasar almıyor. Aynısı mayının alanı için de geçerli; mayınlar mermi yutuyor. |
| K6 | `scripts/Player/player.gd:121-138` | Bir fizik karesinde birden fazla input gelirse hepsi sırayla uygulanıyor; `should_dive`, `should_crouch` gibi bayrakları son gelen eziyor. | İnternet gecikmesinde input'lar topluca geldiğinde **atılma ve eğilme kayboluyor**. |
| K7 | `scripts/Player/player.gd:138` | `move` değeri sunucuda sınırlanmıyor. | Client `move: 50` yollarsa 50 kat hızla gider. Basit bir hız hilesi. `mouse` da normalize edilmiyor. |
| K8 | `scripts/global/game_manager.gd:34` | `load_level` hem `any_peer` hem **unreliable** (varsayılan). | Paket kaybolursa client seviyeyi yüklemez ve oyun başlamaz. Ayrıca herhangi bir client herkese sahne değiştirtebilir. |
| K9 | Genel | Bağlantı kopması ele alınmıyor. Sunucu düşünce client sadece `print` yapıyor (`network_handler.gd:14`). Oyundan çıkan oyuncunun düğümü kalıyor. | Çıkan oyuncu haritada donuk kalır. Onu atılmayla tutan oyuncu varsa `player_onhold.gd:29` serbest bırakılmış nesneye erişip **hata verir**. |
| K10 | `GameManager`, `level.gd` | Maç sonu, tur sonu, yeniden başlatma, lobiye dönüş yok. `game_started` ve `players_ready` hiç sıfırlanmıyor. Tur "Tab" tuşuyla elle başlıyor. | Bir maçtan sonra ikinci maç düzgün başlamaz. |

**PR #130'da düzeltilenler:** K1–K9. K10 tasarım konuşmasına bağlı.
- PR #130 testleri sırasında **yeni bir hata** bulundu ve düzeltildi: input'ta buton yerine metin gelirse karşılaştırma sunucuda hata veriyordu.

**PR #72'de düzeltilenler:** IP ile bağlanma, reload'un host klavyesinden okunması, silah hasarlarının işlememesi, çift ölüm sinyali.
**PR #73'te düzeltilen:** Kamera gecikmesi ve titremesi.

---

## 2. Orta: his, akış ve doğruluk

| # | Nerede | Sorun |
|---|---|---|
| O1 | `ranged_weapon.gd:52, 121` | Silahın nişan yönü sadece sunucuda hesaplanıp senkronla geri geliyor. Client'ta **kendi silahın fareyi gecikmeli takip ediyor**. Nişan lokal hesaplanmalı. |
| O2 | `player.gd:110` | Ateş sadece `just_pressed`. **Basılı tutarak otomatik ateş yok.** SMG ve autogun için gerekli. |
| O3 | `throwable.gd:87-89` | Patlama hasarında görüş kontrolü yok: **duvarın arkasındakine de hasar veriyor**. Taret de duvar arkasını "görüyor"; mermisi duvara çarpsa da sürekli ateş ediyor. |
| O4 | `player.gd:86, 95` | Coyote ve jump buffer `_process`'te (kare hızına bağlı), fizik `_physics_process`'te. Farklı FPS'te zıplama hissi değişir. Ekransız sunucuda `_process` çok farklı hızda döner. |
| O5 | `bomb.tscn` `ExplosionShape` | Patlama alanı 4×4'lük kare, 9.75 katı büyütülmüş. Çarpışma şeklini ölçeklemek Godot'da önerilmez; yarıçaplı bir daire olmalı. |
| O6 | `network_handler.gd:18` | `create_server` hatası kontrol edilmiyor. Port doluysa sessizce lobiye geçiliyor. |
| O7 | `main_menu.tscn` | IP alanı çok satırlı `TextEdit`; Enter'a basınca satır ekleniyor. `LineEdit` olmalı. Bağlantı hatası kullanıcıya gösterilmiyor. |
| O8 | `lobby.tscn`, `lobby.gd` | "Ready" düğmesi aç/kapa ama kod hep `true` yolluyor; hazır durumu geri alınamıyor. Oyuncu listesinde peer ID'leri yazıyor, isim yok. |
| O9 | `ranged_weapon.gd:108/114, 119/198` | `gun_reloaded` ve `gun_shooted` sunucuda iki kez emit ediliyor. HUD iki kez güncelleniyor. Zararsız ama kafa karıştırıcı. |
| O10 | `rpc_play_fire_sfx` / `rpc_play_reload_sfx` | `any_peer`: herhangi bir client herkese ses çaldırabilir. `authority` olmalı. |
| O11 | `gun_controller.gd` `_process` | Silahlar üstünden geçince **otomatik** alınıyor; `interact` tuşu tanımlı ama kullanılmıyor. Tasarım sorusu: silah tuşla mı alınsın? |
| O12 | `player.gd:28` | `_seq` hiç artırılmıyor; input sıra numarası hep 0. Tahmin (prediction) için gerekecek. |
| O13 | Silah sahneleri | `process_mode` senkronlanıyor ama kod `set_process()` kullanıyor; senkron boşa gidiyor. |

---

## 3. Temizlik ve mimari: daha temiz yazılabilir mi?

Evet. Kod çalışıyor ama büyüdükçe zorlaşacak kalıplar var.

### Kırılgan bağlantılar
- `get_parent().get_parent().get_parent().velocity` (`ranged_weapon.gd:240`).
- `get_tree().current_scene.get_node("SpawnManager")` (`ranged_weapon.gd:46`, `bullet.gd:24`).
- `$"../.."` ile GunController bulmak (`ranged_weapon.gd`).

Sahne yapısı değişince sessizce kırılırlar. Çözüm: bağımlılıkları `@export` ya da sinyal ile vermek, spawner'a bir autoload veya grup üzerinden erişmek.

### Tekrar eden kod
- Patlama sesi ve partikülü `mine.gd` ile `throwable.gd`'de birebir kopya. Tek bir `Explosion` sahnesi olmalı; K2 hatası da böylece tek yerden düzelir.
- `throw()` ile `drop_gun()` neredeyse aynı (`gun_controller.gd`).
- `pick_gun()`'daki 4 kollu `match` yerine `weapon_list[ad]` yeterli.
- Durumlardaki (move, onhold, slide) üç ayrı raycast bloğu tek bir yardımcı fonksiyon olabilir.

### Çarpışma katmanları
- `project.godot`'da katmanların ismi yok. Kodda `1 << 4`, `collision_mask = 3`, `17`, `255` gibi sihirli sayılar var.
- K3, K4 ve K5 hatalarının kökü bu.
- Öneri: Proje ayarlarında katmanlara isim ver (`world`, `player`, `projectile_blocker`, `pickup`, `hurtbox`...) ve kodda sabitler kullan.

### Kalıtım yerine bileşen
- `Turret` bir `RangedWeapon`'dan türetilmiş. Bu yüzden `gun_controller` null, `shooter_id 0` gibi istisnalar var.
- Hasar alan her şey ayrı kontrol ediliyor (`is Player`, `is Covered`, `is Turret`...). Bu 3 dosyada tekrar ediyor.
- Çözüm: `HealthComponent` + `Hurtbox` (roadmap P2-01). Vuruş bölgeleri de bunun üstüne kurulacak.

### Tipler ve isimler
- Birçok değişkenin tipi yok (`var player_count = 1`, `var local_inp`, `func spawn_router(data)`).
- Türkçe/İngilizce karışık isimler: `varil`, `sabit_varil`, `healt`, `Scence`, `picakable`, `turrent`, `explotion`, `throwed`.
- `gdlint` 218 bulgu veriyor; çoğu biçim (boşluk, satır uzunluğu).

### Kopya oyuncu sahneleri
- `player.tscn`, `player_b.tscn`, `player_g.tscn` ve `player_r.tscn` neredeyse aynı. Seviye `player_b`'yi kullanıyor.
- Bir düzeltme dördüne ayrı ayrı yapılmak zorunda; K5'te öyle oldu.
- Tek sahne olmalı, renk/SpriteFrames oyuncuya göre verilmeli (Art Bible'daki palette-swap ile).

### Kullanılmayan ya da ölü dosyalar
- `scripts/weapon/weapon.gd`, `melee_weapon.gd`: boş.
- `smg.gd`: hiçbir sahnede yok.
- `scenes/roots/loading.tscn`: var olmayan `level1.tscn`'e gidiyor, kullanılmıyor.
- `scenes/roots/test_level.tscn`: silinmiş asset'lere bağlı, açılmıyor.
- `assets/guns/double_pistol.png`: kullanılmıyor.
- `level.gd`: `player_count` kullanılmıyor.
- `player.gd`: `local_inp` kullanılmıyor.

---

## 4. Eksikler

| Eksik | Roadmap |
|---|---|
| Tur/maç akışı, kazanan, skor, yeniden başlatma | P5-01 |
| Dedicated sunucu, oda kodu | P1-02, P1-03 |
| Bağlantı kopması ve yeniden bağlanma | P1-08 |
| Sunucuda input doğrulama (hız, normalize) | **yeni** → P1 |
| Ayarlar (ses, tuş, ekran) ve kaydı; ses bus'ları | P5-09 |
| Gamepad girişleri (input map'te hiç yok) | P5-09 |
| Testler (gdUnit4) | P0-07 |
| Hata/olay günlüğü (sunucuda log dosyası) | **yeni** → P1-04 ile |

---

## 5. Aseprite olmadan şimdi yapılabilecekler
Hepsi çizimden bağımsız:

1. **Kritik hataların düzeltilmesi (K1–K10):** Çoğu küçük ve tasarım kararı gerektirmiyor. İstisna: K10 maç akışı, tasarımdaki kurallara bağlı.
2. **Çarpışma katmanlarına isim verme + sabitler:** K3, K4 ve K5'in kökünü çözer.
3. **Patlama sahnesi:** Tek bir `Explosion` sahnesi, görüş kontrolü ve daire alan. K2, O3 ve O5'i birlikte çözer.
4. **Dedicated sunucu ve oda sistemi (P1):** En büyük iş. VDS'e kurulum ayrıca senin onayınla.
5. **HealthComponent + Hurtbox (P2-01):** Vuruş bölgelerinin altyapısı.
6. **Ölü dosya ve yazım hatası temizliği, lint temizliği:** Godot editörü kapalıyken yapılmalı (dosya adı değişiklikleri).

**Önerilen sıra:** 1 → 2 → 3 → 6 → 4 → 5.
- Hatalar ve katmanlar kısa iş; sonraki her şeyin zeminini düzeltiyor.
- Sunucu işi en uzunu.
