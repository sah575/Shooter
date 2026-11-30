# Particle Up — Mimari

> Bu doküman iki kısımdan oluşur: **(A) Bugünkü durum ve tespit edilen hatalar**, **(B) Hedef mimari**.
> Kod tabanı: Godot 4.4, GDScript, ENet ile host-authoritative multiplayer.

---

## A. Bugünkü Durum

### Akış
```
main_menu.tscn ──Host/Join──▶ NetworkHandler (ENet, port 12345)
      │
      ▼
lobby.tscn ──herkes Ready──▶ GameManager.start_game() ──rpc──▶ t_level.tscn
      │
      ▼
MatchManager (level.gd) ── peer_ready ──▶ players_loaded ──▶ start_round (sadece print)
      │
      └── [Tab] tuşu ──▶ round_begin ──▶ Spawner.spawn_all()  (oyuncu, kamera, silah)
```

### Katmanlar
| Katman | Dosyalar | Not |
|---|---|---|
| Autoload | `GameManager`, `NetworkHandler`, `Enums` | Global state + ağ |
| Oyuncu | `Player` (CharacterBody2D) + `StateMachine` + 9 state | State'ler sadece **server**'da çalışır |
| Silah | `GunController` → `WeaponPool` → `RangedWeapon` (pistol/shotgun/autogun/sniper) | Silahlar oyuncunun içinde hazır bekliyor, görünürlük ile değişiyor |
| Mermi | `bullet.gd` (raycast projectile), `Sniper` (hitscan) | Her mermi `MultiplayerSpawner` ile ağ üzerinden spawn ediliyor |
| Çevre | `Covered` (varil), `mine.gd`, `Turret`, `Throwable` (bomba), `world_end` | |
| UI | `PlayerPanel` (can, mermi, reload bar) | |

### Ağ modeli
- Client her `_physics_process`'te input sözlüğünü **reliable** RPC ile host'a yolluyor.
- Host input'u uyguluyor, `move_and_slide()` yapıyor; pozisyon `MultiplayerSynchronizer` ile client'a dönüyor.
- Client tarafında **tahmin (prediction) yok** → client'ta her hareket 1 RTT gecikmeli hissedilir.

### Tespit edilen hatalar / riskler (öncelik sırasıyla)

| # | Dosya | Sorun | Etki |
|---|---|---|---|
| B1 | `scripts/global/network_handler.gd:29` | `create_client("localhost", PORT)` — `IP_ADDRESS` hiç kullanılmıyor | LAN/uzaktan bağlanma **çalışmıyor** |
| B2 | `scripts/weapon/ranged_weapon.gd:63` | Reload `Input.is_action_just_pressed("reload")` ile **host'un klavyesinden** okunuyor | Client reload yapamaz; host R'ye basınca **herkesin** silahı reload olur |
| B3 | `scripts/weapon/bullet.gd:53` | `get_damage(1)` sabit; `bullet_damage` export'u kullanılmıyor. Sniper `10` hardcoded | Silah dengesi yapılamıyor |
| B4 | `scripts/Player/player_cam.gd` | Kamera takibi server'da hesaplanıp ağdan senkronlanıyor; `_process` her frame `get_node` yapıyor | Client'ta kamera gecikmeli/titrek |
| B5 | `scripts/Player/player.gd:116` | Input her fizik frame'inde **reliable** RPC | Paket kaybında head-of-line blocking, gecikme birikir |
| B6 | `scripts/weapon/ranged_weapon.gd` `_shoot_once` | Her saçma tanesi ayrı ağ nesnesi (shotgun = 10 spawn/atış) | Bant genişliği, spawn spam |
| B7 | `scripts/level/level.gd` | Round başlatma Tab tuşuna bağlı debug kodu; `start_round` sadece sayıyor | Gerçek maç akışı yok |
| B8 | `scripts/Player/player.gd` + `player_dead.gd` | `player_died` iki yerden emit ediliyor | `drop_gun` iki kez tetikleniyor |
| B9 | `scripts/weapon/mine.gd` | `kill_instantly`, `_apply_damage` kullanılmıyor | Ölü kod |
| B10 | `scripts/menu/lobby.gd` | `LEVEL_1 = res://scenes/level1.tscn` mevcut değil | Ölü kod |
| B11 | `scripts/level/spawn_manager.gd:69` | `Gun_Scence[randi()%4]` sabit 4 | Yeni silah eklenince kırılır |
| B12 | `Enums.GunType` | SMG yok; `smg.gd` hiçbir sahnede yok; `melee_weapon.gd` boş | GDD ile kod uyumsuz |
| B13 | `project.godot` | Stretch modu yok, renderer Forward+; kamera `lerp` ile alt-piksel konumda | **Pixel-perfect değil** (titreme, bulanık kenar) |
| B14 | `sounds/` | Boşluklu/Türkçe karakterli isimler, kopyalar (`autogun _fire`, `autoogun_fire`) | Export/CI'da sorun çıkarabilir |
| B15 | Genel | Yazım hataları: `picakable`, `turrent`, `explotion`, `healt`, `Scence` | Okunabilirlik |

---

## B. Hedef Mimari

### Prensipler
1. **Data-driven:** Silah/düşman/tuzak değerleri `Resource` (`.tres`) dosyalarında; kodda sabit sayı yok.
2. **Composition:** Can, hasar alma, vurma gibi davranışlar component node'lar; `is Player / is Covered / is Turret` zincirleri yok.
3. **Tek otorite:** Host simülasyonu yönetir, client'lar input yollar + görsel tahmin yapar.
4. **Mod bağımsız çekirdek:** PvP ve Roguelike aynı oyuncu/silah/düşman sistemini kullanır; sadece `GameMode` farklıdır.

### Klasör yapısı (hedef)
```
res://
├── autoload/            # EventBus, Net, GameState, SaveManager, AudioBus
├── core/
│   ├── components/      # HealthComponent, Hurtbox, Hitbox, Knockback, Interactable
│   ├── state_machine/   # State, StateMachine (zaten var, buraya taşınır)
│   └── damage/          # DamageInfo (Resource), DamageType enum
├── data/
│   ├── weapons/         # pistol.tres, shotgun.tres ... (WeaponData)
│   ├── enemies/         # grunt.tres, heavy.tres ... (EnemyData)
│   └── upgrades/        # tech + mastery ağaçları (UpgradeData)
├── entities/
│   ├── player/          # player.tscn + states/
│   ├── enemies/         # enemy_base.tscn + ai states/
│   ├── weapons/         # ranged/, melee/, throwables/, projectiles/
│   └── props/           # barrel, crate, glass, table, door
├── hazards/             # mine, turret, laser, spikes, crusher
├── levels/
│   ├── arenas/          # PvP haritaları
│   └── tower/           # roguelike katları (floor_01.tscn ...)
├── modes/               # GameMode (base), PvPMode, RoguelikeMode
├── ui/                  # hud/, menus/, lobby/
├── art/                 # .aseprite kaynak + export edilmiş .png
├── audio/               # sfx/, music/ (ascii, snake_case isimler)
└── tests/               # gdUnit4 testleri
```

### Temel sınıflar

```gdscript
# data/weapons/weapon_data.gd
class_name WeaponData extends Resource
@export var id: StringName
@export var kind: WeaponKind          # PISTOL, SHOTGUN, AUTO, SMG, SNIPER, MELEE, ...
@export var damage: int
@export var fire_rate: float
@export var magazine: int
@export var reserve_ammo: int
@export var reload_time: float
@export var pellets: int = 1
@export var spread_deg: float
@export var projectile_speed: float   # 0 = hitscan
@export var recoil: float
@export var knockback: float
@export var hold_offset: Vector2i     # el pozisyonu (piksel, tamsayı!)
@export var world_sprite: Texture2D
@export var hud_icon: Texture2D
@export var sfx_fire: AudioStream
@export var sfx_reload: AudioStream
```

```gdscript
# core/components/health_component.gd
class_name HealthComponent extends Node
signal changed(current: int, max: int)
signal died(info: DamageInfo)
@export var max_health := 100
func apply(info: DamageInfo) -> void  # sadece server; sonucu rpc ile yayınlar
```

`Hurtbox (Area2D)` → `HealthComponent`'e bağlanır. Mermi/patlama/tuzak sadece `Hurtbox` arar:
```gdscript
var hurt := collider as Hurtbox
if hurt: hurt.receive(DamageInfo.new(source_id, weapon.damage, dir, weapon.knockback))
```
Böylece Player, Enemy, Barrel, Turret, Glass aynı yoldan hasar alır.

### Ağ (hedef)
| Konu | Şimdi | Hedef |
|---|---|---|
| Input | reliable, her frame | `unreliable_ordered`, son 3 input birlikte (redundancy), sequence no |
| Hareket | sadece server | client kendi oyuncusunu **predict** eder, server düzeltmesi gelince reconcile |
| Kamera | server'dan senkron | tamamen **lokal**, sadece kendi oyuncusunu takip eder |
| Mermi | her mermi ağ nesnesi | server `shot(weapon_id, origin, angle, seed)` olayı yollar; client'lar aynı seed ile görsel mermileri üretir, hasar sadece server'da |
| Sunucu | oyunu açan oyuncu host | ✅ **VDS'te sürekli açık, ekransız Godot sunucusu**; sunucu oyuncu değildir |
| Lobi | sabit IP | ✅ **Oda kodu** (max 4 kişi, sadece arkadaşlar); yabancılarla eşleşme ve Steam lobi gelecekte |

### Dedicated sunucu (VDS) — ✅ karar, ayrıntılar 💡 öneri
```
Oyuncular ──ENet/UDP──▶ VDS: particle-up-server (systemd, headless Godot, tek süreç)
                              ├── RoomManager: kod → Room
                              │     └── Room (max 4): kendi SubViewport/World2D'si + MatchManager
                              └── odalar birbirinden izole (ayrı fizik dünyası)
```
- Aynı Godot projesi `--headless` + `dedicated_server` export özelliğiyle Linux'a export edilir; render ve ses kodu sunucuda çalışmaz.
- Kodda `multiplayer.is_server()` artık "oyuncu da olan host" anlamına gelmez: sunucunun peer 1'i oyuncu değildir. Spawner, lobi ve `GameManager` peer 1'i oyuncu listesine eklememeli.
- Odalar: v1'de **tek süreçte birden çok oda**; her odanın oyuncuları yalnız kendi odasının RPC/senkron verisini alır (`MultiplayerSynchronizer.public_visibility=false` + `set_visibility_for`). Basitlik için ilk sürümde **tek oda** ile başlanıp sonra çoğaltılabilir.
- VDS'te hop-server (443/tcp) ve coturn (3478, 49160–49200/udp) çalışıyor; oyun sunucusu bunlara dokunmadan **ayrı bir UDP portu** kullanır (öneri: 24600/udp). UFW kuralı, systemd servisi ve kurulum **kullanıcı onayıyla** yapılır.
- Dağıtım: CI'da Linux sunucu build'i → `deploy/` script'i ile VDS'e kurulum (P2P projesindeki `install.sh` deseni).

### Oyun modları
```gdscript
class_name GameMode extends Node
func on_player_joined(id) / on_player_died(id, info) / on_round_start() / check_end_condition()
```
- `PvPMode`: rastgele spawn, silah spawn noktaları, daralan tehlike, son kalan kazanır, skor tablosu.
- `RoguelikeMode`: kat listesi, düşman dalgaları, respawn hakkı, kat temizlenince kapı açılır, run sonu → tech puanı kaydı.

### Kayıt (meta-progression)
`SaveManager` → `user://save.cfg` (ConfigFile): tech puanı, açılan yükseltmeler, aktif silah ustalığı + puanı.

### Kodlama standardı
- Statik tip her yerde (`var x: int`), `class_name` her script'te.
- Dosya/klasör: `snake_case`, ASCII. Node: `PascalCase`.
- `gdformat` + `gdlint` CI'da zorunlu (bkz. `.github/workflows/ci.yml`).
