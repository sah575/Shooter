# PARTICLE UP — Mini GDD

> 📚 Dokümanlar: [Mimari](docs/ARCHITECTURE.md) · [Oyun Tasarımı](docs/GAME_DESIGN.md) · [Art Bible](docs/ART_BIBLE.md) · [Roadmap](docs/ROADMAP.md)

---

## Temel Konsept
**Particle Up**, hızlı tempolu, hareket odaklı 2D çok oyunculu platform nişancı oyunudur. İki ana oyun modu vardır:

- **Roguelike Tırmanış (tek/coop):** Oyuncu en alt katta başlar ve üst kata ulaşana kadar düşmanlarla savaşarak katları temizler.  
- **PvP Arena (son kalan kazanır):** Küçük arenalarda kısa turlar; silahları topla, rakiplerini alt et ve hayatta kalan son kişi ol.  

---

## Tasarım Prensipleri
- **Hassasiyet:** Kontroller ve fizik tepkileri sıkı ve öngörülebilir olmalı.  
- **Erişilebilirlik:** Öğrenmesi kolay, ustalaşması zor; okunabilir arayüz ve basit kontroller.  
- **Hızlı Akış:** Dövüş ve hareket bir tren gibi akmalı, minimum bekleme süresi.  

---

## Oynanış Döngüsü

### Roguelike
1. Oyuncu ilk katta silahsız doğar.  
2. Katı keşfeder, silahlar toplar.  
3. Düşmanlarla hareket tabanlı savaşır.  
4. Kat temizlenince bir üst kata çıkar.  
5. Ölürse bir can (respawn hakkı) kaybeder ve aynı katta yeniden doğar.  
6. Respawn hakları biterse koşu (run) sona erer.  

> Ölüm sonrası koşuya sıfırdan başlamak yerine, mevcut katta yeniden doğarsın. Respawn hakların bitince koşu tamamen biter.  

Bu döngüde iki tür kalıcı ilerleme vardır:  
- **Silah Ustalığı**  
- **Teknoloji Yükseltmeleri**  

---

## Ana Özellikler ve Mekanikler

### Hareket
- **Yatay Hareket:** Sağ/sol klasik hareket.  
  ![Yürüyüş](./gifs/walk.gif)  
- **Zıplama ve Hava Kontrolü:** Havadayken yön kontrolü.  
  ![Zıplama](./gifs/jump.gif)  
- **Eğilme (Korunma):** Sabit düşük profil; ateş edilemez.  
  ![Eğilme](./gifs/crouch.gif)  
- **Kayma:** Koşarken eğilerek kayma; küçük hitbox, momentum korunur.  
  ![Kayma](./gifs/slide.gif)  
- **Atılma (Dive):** İleri atılma; ilk temas edilen düşman tutulur ve yere çarpıldığında beraber düşülür.  
  ![Atılma](./gifs/dive.gif)  

### Dövüş

#### Hareket Tabanlı
- **Kayma Çarpması:** Kayarak düşmana çarpıp hasar ver.  
- **Atılma Darbesi:** Düşmanı tutarak yere çarptığında kısa süreli sersemletme.  

#### Tekme
- Yakın menzilli, hızlı hasar ve geri itme.  

#### Ateşli Silahlar
- **Tabanca:** Düşük hasar, orta menzil.  
- **Pompalı:** Yüksek yakın mesafe hasarı.  
- **Otomatik Silah:** Orta menzil, yüksek atış hızı.  
- **SMG:** Düşük menzil, çok yüksek atış hızı.  

| Silah   | Mermi | Menzil | Hasar | Hız  | Tepme | Atış Hızı |
|---------|-------|--------|-------|------|-------|----------|
| Tabanca | ⭐⭐   | ⭐⭐    | ⭐    | ⭐⭐   | ⭐    | ⭐⭐       |
| Pompalı | ⭐    | ⭐     | ⭐⭐⭐  | ⭐⭐   | ⭐⭐⭐  | ⭐        |
| Otomatik| ⭐⭐   | ⭐⭐    | ⭐⭐   | ⭐⭐   | ⭐⭐   | ⭐⭐       |
| SMG     | ⭐⭐   | ⭐     | ⭐    | ⭐⭐   | ⭐⭐⭐  | ⭐⭐⭐      |

#### Yakın Dövüş Silahları
- **Balta:** Yüksek hasar, orta menzil, yavaş toparlanma.  
- **Süpürge/Asa:** Düşük hasar, uzun menzil, orta toparlanma.  
- **Bıçak:** Yüksek hasar, kısa menzil, hızlı toparlanma.  

| Silah | Menzil | Hasar | Toparlanma |
|-------|--------|-------|------------|
| Balta | ⭐⭐    | ⭐⭐⭐  | ⭐          |
| Asa   | ⭐⭐⭐   | ⭐    | ⭐⭐         |
| Bıçak | ⭐     | ⭐⭐   | ⭐⭐         |

#### Atılabilir
- **El Bombası:** Kısa gecikmeden sonra alan hasarı.  
- **Molotof:** Çarptığı yerde yanma alanı yaratır.  

#### Özel Silahlar
- **Sniper:** Çok hızlı, çok uzun menzilli mermi.  
- **Testere:** Çok yakın mesafede ölümcül.  
- **RPG:** Uzun menzilli patlayıcı; geniş alan hasarı.  

---

### Silah Ustalığı
Her silah için ayrı bir ustalık ağacı vardır. Ustalık koşular arasında korunur, ancak bir seferde yalnızca **tek silah ustalaştırılabilir**.  
Oyuncu, seçilen silahla düşman öldürdükçe ustalık puanı kazanır.  

#### Genel Ustalıklar
- Kayarken ateş etme  
- Daha hızlı doldurma  
- Daha az geri tepme  
- Kayarken doldurma  

#### Tabanca
- Sekerek giden mermi  
- Çift tutuş  
- Ters çift tutuş  
- Keskin atış (kaskı tek atışta kırar)  

#### Pompalı
- Çift doldurma  
- Geriye itme  
- Düşman delme  
- Kapı kırma  

#### Otomatik Silah
- Hassas nişan (minimum geri tepme)  
- Keskin göz (nişan noktaları)  
- Uzun süre ateşledikçe artan hasar  

#### SMG
- Çift tutuş  
- ? (geliştirilecek)  

---

### Teknoloji Yükseltmeleri
Oyuncu koşular boyunca topladığı **teknoloji puanları** ile yeni özellikler açar. Bu yükseltmeler koşuya başlamadan seçilir.  

- Daha fazla can hakkı  
- Atılan yakın dövüş silahları hasar verir (balta, bıçak)  
- Kayma düşman çarpar  
- Kayma hız artışı  
- Atılma düşmanı tutar  
- Atılma hız artışı  
- Atılma sırasında silah alma (oyuncunun silahı yoksa)  
- Çift zıplama  
- Düşmanlar patlar  
- Düşmanlar mermi düşürür  
- Başlangıç silahını seçme  
- Başlangıçta silah ustalığı avantajı  
- Tekme düşmanı daha uzağa iter  

---

## Bölüm Dizaynı

Bölümler öncdeden berlirlenmiş ve sabit. Düşmanlar önceden belirlenmiş rastgele nokatlarada spawnlanır. Spawn noktları koşu sonunda değişir.

---

## Çevre
- **Kırılabilir Cam (duvar/zemin):** Ateş ederek veya atılarak kırılır.  
- **Mayınlar:** Temasla patlar.  
- **Taretler:** Görüş alanındaki oyuncuya ateş eder.  
- **Siper Nesneleri:** Masalar/sandıklar çevrilebilir.  
- **Fizik Nesneleri:** Variller, kutular gibi klasik fizik etkileşimli nesneler.  

---

## PvP Modu (Son Kalan)
- Oyuncular arenada rastgele noktalarda silahsız doğar.  
- Haritada bulunan silahlar toplanabilir.  
- Amaç: Rakipleri elemek, en son hayatta kalmak.  
- Kısa turlar; isteğe bağlı daralan güvenli alan veya tehlike artışı eklenebilir.  

---

## Hedef Platform & Oyuncu Kitlesi

### Platform
- PC (klavye/fare ve gamepad desteği).  

### Hedef Kitle
- Arkadaşlarıyla hızlı, rekabetçi, aksiyon dolu oyun oynamayı seven oyuncular.  
- Zorluk ve beceri isteyen oyunlardan hoşlananlar.  

---

## Görsel Stil
- **Pixel Art:** Net silüetler, okunabilirlik odaklı. Efektler hız ve etkiyi vurgular.  
- **Ölçek:** 1 metre = **16 piksel** (seviye tasarımı ve animasyonlar bu ölçeğe göre yapılır).  

---

## Dengeleme Efsanesi
- ⭐ = düşük / kısa / yavaş  
- ⭐⭐ = orta  
- ⭐⭐⭐ = yüksek / uzun / hızlı  

