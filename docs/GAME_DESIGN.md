# Particle Up — Oyun Tasarımı (geliştirilmiş)

> Ana kaynak `GDD.todo.md`. Bu doküman onu sayısal hale getirir ve eksikleri tamamlar.

## 1. Çekirdek his (30 saniyelik döngü)
**Kay → atıl → ateş et → silahı fırlat → yenisini kap.**
Her silah az mermili; boşalınca fırlatmak (hasar + stun) ve yeni silah kapmak ana ritim. Bu, hareketi ve haritayı sürekli kullanmaya zorlar.

## 2. Sayısal denge (başlangıç değerleri — `data/weapons/*.tres`)

Oyuncu canı: **100**. Kafa yok (2D), ama **kask** sistemi: Heavy düşmanlar ilk vuruşu emer.

| Silah | Hasar | Saçma | Atış/sn | Şarjör | Yedek | Reload | Hız (px/s) | Yayılma | Not |
|---|---|---|---|---|---|---|---|---|---|
| Pistol | 25 | 1 | 4 | 8 | 24 | 0.9 | 500 | 2° | 4 vuruşta öldürür |
| Shotgun | 12 | 8 | 1.2 | 2 | 8 | 1.2 | 400 | 14° | yakında tek atış öldürür, geri itme |
| Autogun | 15 | 1 | 4 burst×3 | 30 | 60 | 1.4 | 450 | 4° | 3'lü seri |
| SMG | 9 | 1 | 12 | 30 | 60 | 1.2 | 450 | 7° | |
| Sniper | 100 | 1 | 0.7 | 1 | 4 | 1.5 | hitscan | 0° | lazer nişan görünür (karşı oyun) |
| RPG | 80 alan | 1 | 0.5 | 1 | 2 | 2.0 | 250 | 0° | roket atlama |
| Fırlatılan silah | 20 + 0.5s stun | — | — | — | — | — | — | — | her silah |
| Tekme | 15 + itme | — | 2.5 | — | — | — | — | — | |
| Slide tackle | 10 + yere düşürme | — | — | — | — | — | — | — | |
| Grenade | 70 alan (r=40px) | — | — | — | — | — | — | — | 2 sn fitil |
| Mine | 60 + büyük itme | — | — | — | — | — | — | — | |

## 3. Hareket değerleri (16 px = 1 m)
| Parametre | Değer |
|---|---|
| Koşu hızı | 100 px/s (6.25 m/s) |
| Zıplama | ~3 tile yükseklik |
| Coyote time | 0.1 s (var) |
| Jump buffer | 0.1 s (şu an 0.05, artırılmalı) |
| Değişken zıplama | tuş bırakılınca dikey hız × 0.5 (**eksik**) |
| Slide | 0.5 s, hız korunur, hitbox yarı yükseklik |
| Dive | 120 / -175, iniş yüksekliği > 5 tile ise yere serilme |

## 4. Modlar

### PvP Arena
- 2–4 oyuncu, tur süresi 90 sn; 60. saniyeden sonra harita kenarından **yükselen lav/asit** (daralan alan).
- İlk 5 tura ulaşan kazanır. Tur arası 3 sn skor ekranı.
- Silah spawn: tur başında, 20 sn'de bir rastgele 1 silah.
- Haritalar: tek ekran (320×180 – 480×270), simetrik olmayan ama dengeli.

### Roguelike Tırmanış
- Kule: 4 bölge × 5 kat + boss katı = 21 kat.
- Kat yapısı: el yapımı oda, **spawn noktaları ve silah setleri her run'da karışık**.
- Kat hedefi: tüm düşmanları temizle → asansör açılır.
- Respawn hakkı: 3 (tech ile 5'e kadar). Respawn = katın başı, silahsız.
- Run ödülü: tech puanı = kat × 10 + boss bonusu.
- Coop: 2 oyuncu, düşman sayısı × 1.5, ölen oyuncu diğeri yaşarken 10 sn sonra döner.

## 5. Eksik / önerilen eklemeler
1. **Hit-stop + ekran sarsıntısı + beyaz flash** — vuruş hissinin %50'si buradan gelir.
2. **Değişken zıplama ve duvar tırmanma (wall-slide/kick)** — dikey kule için kritik.
3. **Silah fırlatma hasarı** — GDD'de tech'te ama temel mekanik olmalı.
4. **Tekme** — GDD'de var, kodda yok.
5. **Kırılabilir cam + kapı** — kodda yok.
6. **Masa devirme siperi** — kodda yok.
7. **Ölümden sonra izleyici kamerası (PvP)**.
8. **Gamepad + aim assist** (yalnızca gamepad'te hafif mıknatıs).
9. **Ayarlar menüsü**: ses, tuş atama, ekran ölçeği.
10. **Replay/killcam** (ileri aşama).

## 6. Kontroller (öneri)
| Aksiyon | Klavye/Fare | Gamepad |
|---|---|---|
| Hareket | A/D | Sol stick |
| Zıpla | Space | A |
| Eğil/Kay | S | B |
| Atıl | Shift | X (havada/koşarken) |
| Ateş | Sol tık | RT |
| Silah fırlat | Sağ tık | LB |
| Bomba | G | RB |
| Tekme | F | Y |
| Reload | R | X (yerde) |

> Şu an atılma W, etkileşim F, silah fırlat Q. W'nin "yukarı"/kapı/merdiven için boş kalması öneriliyor.
