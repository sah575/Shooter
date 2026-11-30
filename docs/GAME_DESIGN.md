# Particle Up — Oyun Tasarımı

> Bu doküman `GDD.todo.md`'nin yerini alır (o dosya güncel değil).
> Her başlık üç türden birine ayrılmıştır:
> - ✅ **Karar:** Seninle konuşulup kesinleşti.
> - 💡 **Öneri:** Benim önerim; onayın gerekiyor.
> - ❓ **Açık soru:** Henüz konuşulmadı.
>
> Son güncelleme: 2026-11-30

---

## 1. Vizyon ve öncelik

| Konu | Durum | İçerik |
|---|---|---|
| İlk ana hedef | ✅ | **PvP Arena** modunu bitirmek. Diğer her şey bundan sonra. |
| Oyuncu sayısı | ✅ | Bir odada en fazla **4** kişi. |
| Kimlerle oynanır | ✅ | Şimdilik **sadece arkadaşlar**, oda kodu ile. Yabancılarla eşleşme gelecekteki iş. |
| Sunucu | ✅ | Kullanıcının VDS'inde **sürekli açık tek bir sunucu**, içinde odalar. Oyuncu host olmaz. |
| Kısa vade | ✅ | Arkadaşlarla oynanabilir bir build. |
| Uzun vade | ✅ | **Steam**'de yayın. |
| İkinci mod | ✅ | **Kule tırmanışı**: tek kişilik ya da co-op, hikaye modu olabilir. PvP'den sonra. |

### Tasarım ilkeleri
1. **Ölümcül ve hızlı:** 1–2 vuruşta ölüm. Turlar kısa, hata pahalı.
2. **Nereden vurduğun önemli:** Kafa, gövde ve bacak farklı hasar alır. İyi nişan ödüllendirilir.
3. **Saklan, kandır, yakala:** Siper ve görünmezlik (sis, karanlık, çalılık) çekirdek mekanik. Pusu kurmak da ateş etmek kadar önemli.
4. **Hareket silahtır:** Kayma, atılma, tekme ve silah fırlatma dövüşün parçası.

---

## 2. Can ve vuruş bölgeleri

### ✅ Karar
- 1–2 vuruşta ölüm.
- Kafa, gövde ve bacaktan alınan hasar farklı.

### 💡 Öneri: hasar modeli
- Can: **100**. Tur başında dolu doğulur, tur içinde can yenilenmez.
- Her silahın bir **gövde hasarı** var. Kafa ve bacak bunun çarpanı.

| Bölge | Çarpan | Ek etki |
|---|---|---|
| Kafa | ×2.0 | Kan + kısa hit-stop (vuruşu hissettirmek için) |
| Gövde | ×1.0 | — |
| Bacak | ×0.75 | 0.6 sn **yavaşlatma** (hız %50). Kaçmayı zorlaştırır. |

**Öneri silah değerleri:**
- İlk değerler; oynayıp ayarlarız.
- Hedef: gövdeye 2 vuruş, kafaya 1 vuruş.
- PR #72'deki geçici sayılar bu tabloyla değişecek.

| Silah | Gövde | Kafa | Bacak | Gövdeye kaç vuruş |
|---|---|---|---|---|
| Pistol | 55 | 110 | 41 | 2 |
| Revolver | 70 | 140 | 53 | 2 (yavaş, isabetli) |
| SMG | 34 | 68 | 26 | 3 (çok hızlı) |
| Autogun | 45 | 90 | 34 | 3'lü seri, seri isabet = ölüm |
| Shotgun (saçma başına, 8 saçma) | 18 | 36 | 14 | yakında 1, uzakta 3+ |
| Sniper | 100 | 200 | 75 | 1 (bacak hariç) |
| Fırlatılan silah | 35 + 0.5 sn sersemletme | — | — | — |
| Tekme | 20 + itme | — | — | — |

### 💡 Öneri: vuruş bölgelerinin boyutu
- Karakterin üç ayrı vuruş kutusu var (kafa, gövde, bacak).
- Duruşa göre değişiyorlar:
  - **Eğilince:** Kafa aşağı iner, bacak bölgesi küçülür.
  - **Kayarken ve atılırken:** Yatay tek bir kutu olur, gövde sayılır.
  - **Yerde yatarken:** Kafa kutusu yerde kalır; kafadan vurulabilir.
- Mermi ilk çarptığı kutunun hasarını verir.
- Bu, karakter boyutuyla doğrudan ilgili. Şu anki karakter 15 piksel boyunda, kafa sadece **4 piksel**. Ekranda kafayı vurmak çok zor. Ayrıntısı Art Bible'da (karakteri 22 piksele büyütme önerisi).

---

## 3. Saklanma ve görünürlük (çekirdek mekanik)

### Bugünkü durum (koddan)
Koddaki tek saklanma yolu **eğilip siperin arkasına geçmek**:
- Ayakta vuruş kutusu 6×15, eğilince 6×10. Varil 8×11. Eğilen oyuncu varilin arkasında tamamen kayboluyor; ayaktayken üst 4 pikseli (kafa) açıkta kalıyor. Bu iyi bir temel.
- Eğilirken ateş edilemiyor ve silah gizleniyor.
- Variller sabit (`freeze`) ve 100 mermiye dayanıyor. Fiilen kırılmaz bir duvar gibi.
- Çalılık çizimi var ama bir mekaniği yok; sadece dekor.
- Görünmezlik / sis / karanlık **hiç yok**. Her oyuncu her şeyi görüyor.

### 💡 Öneri: iki ayrı kavram

**A. Siper (fiziksel):** Mermiyi durdurur.

| Siper | Davranış |
|---|---|
| Alçak siper (varil, sandık) | Eğilen oyuncuyu tamamen saklar, ayaktakinin kafası açıkta kalır. **Kırılabilir:** 6–10 mermi. |
| Yüksek siper (duvar, konteyner) | Ayaktaki oyuncuyu da saklar. Kırılmaz. |
| Masa | `etkileşim` tuşuyla devrilir, alçak siper olur. Shotgun ile kırılır. |
| Cam | Mermiyi yavaşlatır, 2 vuruşta kırılır. Arkası görünür. |
| Patlayıcı varil | Siper gibi durur ama 3 vuruşta patlar. Arkasında saklanan ölür. |

**B. Gizlenme (görsel):** Mermiyi durdurmaz, **seni görünmez yapar**.

| Gizlenme alanı | Kaynak | Süre |
|---|---|---|
| **Sis bombası** ✅ | Atılabilir | 8 sn, yarıçap ~40 px, yavaşça dağılır |
| Çalılık / perde | Haritada sabit | Kalıcı |
| Karanlık bölge | Haritada; ışık şalteri ile açılıp kapanabilir | Kalıcı / değişken |
| Havalandırma kanalı | Haritada; içinde sadece eğilerek gidilir | Kalıcı |

**Gizlenme kuralları (öneri):**
1. **Sen kendini görürsün:** Kendi karakterin yarı saydam ve dış çizgili görünür. ✅ (istediğin buydu)
2. **Başkaları seni göremez:** Gizlenme alanının içindeysen, diğer oyuncuların ekranında karakterin, silahın ve nişan çizgin çizilmez.
3. **Seni ele veren şeyler** (karşı oyun için şart; yoksa sis yenilmez olur):
   - **Ateş etmek:** Namlu ışığı ve mermi izi görünür, 0.5 sn boyunca siluetin belirir.
   - **Vurulmak:** Kan efekti görünür.
   - **Çok yakınlık:** 16 px içindeki rakip seni silüet olarak görür.
   - **Ayak sesi:** Koşarken ses çıkar, yürürken (yavaş) sessiz. Ses yönlüdür.
   - **Gizlenme alanına girip çıkarken:** Kısa bir "hışırtı" efekti olur.
4. **Aynı sisin içindeki iki oyuncu** birbirini sadece yakın mesafede görür.
5. **Patlamalar sisi dağıtır** ve bir delik açar. Bu, sise karşı bir cevap.
6. **Mermiler sisin içinden geçer.** Kör ateş mümkün ama seni ele verir.

**Ağ ve hile notu:**
- **v1:** Gizleme client tarafında yapılır (sprite çizilmez). Arkadaşlarla oynarken yeterli.
- **Steam öncesi:** Gizlenen oyuncunun konumu sunucudan diğer client'lara **hiç gönderilmemeli** (interest management). Yoksa hile ile görülebilir. Board'a gelecekteki iş olarak eklenecek.

---

## 4. Silahlar

### ✅ Karar
Silah çeşidi artacak.

### 💡 Öneri: PvP v1 cephaneliği
Her silahın bir rolü var. Sınıf yok; silahlar haritada bulunuyor.

| Silah | Rol | Şarjör | Not |
|---|---|---|---|
| Pistol | Her yerde, güvenilir | 8 | Mevcut |
| Revolver | Ağır tabanca, kafa avcısı | 6 | Yeni |
| SMG | Yakın mesafe, saçarak | 30 | Script var, sahnesi yok |
| Autogun | Orta mesafe, 3'lü seri | 30 | Mevcut |
| Shotgun | Yakında tek atış, geri tepme seni iter | 2 | Mevcut |
| Sniper | Uzak mesafe; nişan alırken **lazer görünür** (karşı oyun) | 1 | Mevcut |
| RPG | Alan hasarı, roket zıplama | 1 | Nadir spawn |
| Bıçak | Sessiz, sisin içinde arkadan tek vuruş | — | Yakın dövüş |
| Beyzbol sopası | Geri itme, mermiyi saptırır (zamanlama ile) | — | Yakın dövüş |

Her silah **fırlatılabilir** (35 hasar + sersemletme). Mermisi biten silah çöp değil, mermi gibi kullanılır.

---

## 5. Atılabilirler (bombalar)

### ✅ Karar
Bomba çeşidi artacak. Sis bombası olacak.

### 💡 Öneri

| Atılabilir | Etki |
|---|---|
| El bombası | 2 sn fitil, alan hasarı, sisi dağıtır. (Mevcut) |
| **Sis bombası** | 8 sn görünmezlik alanı (bkz. §3) |
| Flaş bombası | Patlamaya bakan oyuncuların ekranı 1.5 sn beyaza döner |
| Molotof | 4 sn yanan alan, alan kontrolü |
| Yapışkan bomba | Duvara veya oyuncuya yapışır |
| **Sahte bomba (decoy)** | Sahte ayak sesi ve kısa sahte silüet çıkarır; saklanma mekaniğiyle güzel oynar |

Taşıma sınırı: 1 bomba slotu. Haritadan alınır.

---

## 6. Tuzaklar

### ✅ Karar
Tuzak çeşidi artacak.

### 💡 Öneri

| Tuzak | Etki | Gizlenmeyle ilişkisi |
|---|---|---|
| Mayın | Temasla patlar. (Mevcut) | Yanıp sönen LED ile karanlıkta görünür |
| Taret | Görüş alanındakine ateş eder. (Mevcut) | **Sisteki oyuncuyu göremez** |
| Lazer tuzağı | Geçeni alarm sesi ile ele verir (sadece ses, hasar yok) | Sisteki oyuncuyu da yakalar |
| Diken | Düşeni öldürür | — |
| Ezici pres | Zamanlı, iki duvar arasında | — |
| Elektrikli zemin | Şalterle açılıp kapanır | — |
| Kırılan platform | Üstüne basınca 1 sn sonra düşer | — |
| Patlayıcı varil | 3 vuruşta patlar | — |

---

## 7. Haritalar

### ✅ Karar
PvP için **en az 5 harita**.

### 💡 Öneri
- Her haritanın bir teması ve bir **özel mekaniği** var.
- Boyut 1–2 ekran arası (320×180 ile 640×360 arası), kamera takip ediyor.

| # | Harita | Özel mekanik |
|---|---|---|
| 1 | **İnşaat** (mevcut tileset) | Vinçten düşen kirişler, iskeleler, tek yönlü platformlar |
| 2 | **Ofis katı** | Cam duvarlar, devrilebilir masalar, **ışık şalteri** (tüm kat kararır → gizlenme) |
| 3 | **Laboratuvar** | Lazer tuzakları, elektrikli zemin, havalandırma kanalları |
| 4 | **Gece çatısı** | Yağmur, rüzgar sisi bir yöne iter, helikopter projektörü dolaşır (ışığa yakalanan görünür) |
| 5 | **Liman deposu** | Konteyner koridorları, vinçle hareket eden konteyner, karanlık köşeler, çalılık |

---

## 8. Maç akışı (PvP)

### ✅ Karar
- Arkadaşlar oda kodu ile aynı odaya girer.
- Bir odada en fazla 4 kişi.
- Sunucu VDS'te sürekli açık.

### 💡 Öneri
1. **Ana menü:** "Oda kur" (kod üretir) veya "Odaya katıl" (kod gir).
2. **Lobi:** Renk seçimi, harita seçimi ya da rastgele, tur sayısı. Herkes "Hazır" der.
3. **Tur:**
   - Rastgele noktalarda silahsız doğulur.
   - Silahlar tur başında ve 20 sn'de bir doğar.
   - Tur süresi 90 sn.
   - 60. saniyede **ani ölüm** başlar: haritaya göre lav yükselir ya da ışıklar söner.
4. **Tur sonu:** Son kalan 1 puan alır. 3 sn skor ekranı.
5. **Maç sonu:** İlk 5 puana ulaşan kazanır. Rövanş ya da lobiye dönüş.
6. **Ölünce:** Hayattaki birini izlersin (izleyici kamera).

---

## 9. Hareket

Mevcut hareketler kalıyor: yürüme, zıplama, eğilme, kayma, atılma, yere serilme.

### 💡 Öneri: eklenecekler
- Değişken zıplama (tuşu erken bırakınca alçak zıplama).
- Tekme.
- Duvar kayması.

### ❓ Açık soru
- **Duvar zıplaması** PvP'ye uyar mı?

---

## 10. Kule tırmanışı (ikinci mod)

### ✅ Karar
- PvP'den sonra yapılacak.
- Tek kişilik ya da co-op olacak, hikaye modu olabilir.

### 💡 Öneri
- Aynı çekirdeği kullanır: karakter, silahlar, vuruş bölgeleri, gizlenme.
- Gizlenme burada **gizlilik oynanışına** dönüşür: düşmanların görüş konisi olur, sisle geçilir, bıçakla arkadan öldürülür.
- Ayrıntılı tasarım PvP bittikten sonra konuşulacak.

### Ayrıca konuşulacak
- Silah ustalığı ve teknoloji yükseltmeleri sistemi (`GDD.todo.md`'den).

---

## 11. Gelecekteki işler (şimdilik yok)
- Yabancılarla eşleşme (matchmaking).
- Steam entegrasyonu: lobi, başarımlar, arkadaş daveti.
- Gizlenen oyuncunun konumunu sunucuda saklama (hile önleme).
- Takım modları (2v2).

---

## 12. Açık sorular
1. §2'deki vuruş bölgesi çarpanları ve bacak yavaşlatması uygun mu?
2. §3'teki "seni ele veren şeyler" listesi: hangileri kalsın, hangileri çıksın?
3. Bu turdaki silah, bomba ve tuzak listesinden çıkarmak ya da eklemek istediğin var mı?
4. Harita temaları uygun mu? Kendi harita fikirlerin var mı?
5. Tur ve maç uzunlukları (90 sn, ilk 5) uygun mu?
6. Karakteri büyütmeyi (Art Bible) onaylıyor musun?
