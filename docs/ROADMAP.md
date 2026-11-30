# Particle Up — Roadmap

Ana hedef: **PvP Arena v1** (arkadaşlarla, VDS üzerinde, 5 harita). Ardından Steam, en son Kule modu.

Format: `- [ ] [ID] Başlık | label1,label2 | açıklama`
`tools/create_board.py` bu dosyadan board üretir. Milestone = `##` başlığı.

## P0 - Altyapi
- [x] [P0-01] Pixel-perfect render ve lokal kamera | infra,art | PR #73.
- [x] [P0-02] Godot 4.7.2'ye geçiş | infra | PR #73.
- [ ] [P0-03] CI: lint, headless import, export | infra,ci | PR #71; lint temizliği sonra zorunlu yapılacak.
- [ ] [P0-04] Ses dosyalarını yeniden adlandır (ascii, ogg) | cleanup |
- [ ] [P0-05] Yazım hatalı dosya adlarını düzelt | cleanup | picakable, turrent, explotion, healt, Scence.
- [ ] [P0-06] Klasör yapısını hedef mimariye taşı | refactor | docs/ARCHITECTURE.md.
- [ ] [P0-07] gdUnit4 ve ilk testler | infra,test |
- [ ] [P0-08] export_presets.cfg repoya al (istemci + sunucu preset) | infra,ci |

## P1 - Sunucu ve Ag (VDS)
- [x] [P1-01] Kritik ağ/silah hataları | bug,net | PR #72 (IP, reload, hasar, çift ölüm).
- [ ] [P1-02] Dedicated sunucu modu (peer 1 oyuncu değil) | net | Spawner/lobi/GameManager sunucuyu oyuncu saymasın.
- [ ] [P1-03] Oda sistemi: kod üret, koda katıl, max 4 | net,ui |
- [ ] [P1-04] Linux headless sunucu export + systemd + deploy script | net,infra | VDS'e kurulum kullanıcı onayıyla.
- [ ] [P1-05] Input: unreliable_ordered + redundancy | net |
- [ ] [P1-06] Client-side prediction + reconciliation | net |
- [ ] [P1-07] Mermiyi ağ nesnesi olmaktan çıkar (shot olayı + seed) | net,combat |
- [ ] [P1-08] Bağlantı kopması / yeniden bağlanma / oda temizliği | net |

## P2 - Cekirdek Dovus
- [ ] [P2-01] HealthComponent + Hurtbox + DamageInfo | refactor,combat |
- [ ] [P2-02] Vuruş bölgeleri: kafa/gövde/bacak + duruşa göre kutular | combat | GAME_DESIGN §2.
- [ ] [P2-03] WeaponData Resource ve yeni hasar tablosu | refactor,combat | GAME_DESIGN §2/§4.
- [ ] [P2-04] Bacak vuruşu yavaşlatma, kafa hit-stop | combat,juice |
- [ ] [P2-05] Kırılabilir siper (varil, sandık), devrilen masa | combat,level | GAME_DESIGN §3A.
- [ ] [P2-06] Görünürlük sistemi (gizlenme alanları, kendini yarı saydam gör) | combat,stealth | GAME_DESIGN §3B.
- [ ] [P2-07] Ele veren şeyler: ateş, vurulma, yakınlık, ayak sesi | combat,stealth,audio |
- [ ] [P2-08] Tekme, silah fırlatma hasarı, değişken zıplama | gameplay |
- [ ] [P2-09] Hit-stop, ekran sarsıntısı, beyaz flaş | juice |

## P3 - Icerik
- [ ] [P3-01] Revolver, SMG, RPG | content,combat |
- [ ] [P3-02] Bıçak, beyzbol sopası (yakın dövüş) | content,combat |
- [ ] [P3-03] Sis bombası | content,stealth | GAME_DESIGN §5.
- [ ] [P3-04] Flaş, molotof, yapışkan, decoy | content,combat |
- [ ] [P3-05] Tuzaklar: lazer alarm, diken, pres, elektrik, kırılan platform, patlayıcı varil | content,level |
- [ ] [P3-06] Taret sisteki oyuncuyu görmesin, mayın LED | content,stealth |

## P4 - Cizim (Antigravity)
- [ ] [P4-01] docs/art/REQUESTS.md ve HANDOFF.md düzeni | art | ART_BIBLE §6.
- [ ] [P4-02] Palet (32 renk, mevcut tileset tabanlı) | art |
- [ ] [P4-03] Karakter 22 px, tüm animasyonlar, palette-swap | art | Karar bekliyor (ART_BIBLE §2).
- [ ] [P4-04] Silah seti (elde, yerde, HUD), 8 yön | art |
- [ ] [P4-05] Atılabilirler + VFX (sis bulutu dahil) | art,vfx |
- [ ] [P4-06] Tuzak ve siper seti | art |
- [ ] [P4-07] HUD ve menü | art,ui |
- [ ] [P4-08] export script + palet/boyut kontrolü CI | art,ci |

## P5 - PvP Arena v1
- [ ] [P5-01] Maç akışı: lobi, tur, skor, ilk 5, rövanş | gameplay,ui | GAME_DESIGN §8.
- [ ] [P5-02] Ani ölüm (60. sn) | gameplay |
- [ ] [P5-03] İzleyici kamera | gameplay |
- [ ] [P5-04] Harita 1: İnşaat | level |
- [ ] [P5-05] Harita 2: Ofis katı (ışık şalteri) | level |
- [ ] [P5-06] Harita 3: Laboratuvar (lazer, kanallar) | level |
- [ ] [P5-07] Harita 4: Gece çatısı (rüzgar, projektör) | level |
- [ ] [P5-08] Harita 5: Liman deposu (konteyner vinci) | level |
- [ ] [P5-09] Ayarlar: ses, tuş atama, ekran ölçeği, gamepad | ui,input |
- [ ] [P5-10] Arkadaşlarla playtest turu | release |

## P6 - Steam
- [ ] [P6-01] Steamworks / GodotSteam entegrasyonu | release |
- [ ] [P6-02] Sunucuda görünürlük filtresi (hile önleme) | net,stealth | GAME_DESIGN §3 notu.
- [ ] [P6-03] Müzik ve ses mix | audio |
- [ ] [P6-04] Mağaza sayfası, trailer | release |

## P7 - Kule Modu (sonra)
- [ ] [P7-01] Kule modu tasarım konuşması | design | Hikaye, tek/co-op, ustalık ve teknoloji sistemi.

## Gelecek
- [ ] [F-01] Yabancılarla eşleşme | net |
- [ ] [F-02] Takım modları (2v2) | gameplay |
