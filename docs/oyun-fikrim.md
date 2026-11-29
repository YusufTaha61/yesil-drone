# Oyun Fikrim: Yeşil Dron (3D hypercasual)

Modül 11 belgesi. Kursun "Oyun Fikrim" şablonuna göre dolduruldu; Modül 12'de bu belgeden oynanabilir oyun yapılacak.
Önceki 2D sürüm (oyun.tscn) ve oyun planı: [oyun-plani.md](oyun-plani.md).

## 1. Oyunun adı
Yeşil Dron

## 2. Oyuncu kim ve amacı ne
Oyuncu, küçük bir orman adasında uçan sevimli bir dronu yönetir. Amaç üç yangını söndürüp
yerlerine fidan dikmek. Hedef kitle: kısa, hemen anlaşılan ve her başarılı harekette tatmin
veren bir 3D hypercasual oyun arayanlar.

## 3. Oyuncu neler yapabilir
- WASD veya ok tuşlarıyla dronu yatayda hareket ettirir; dron sabit yükseklikte uçar.
- **Space**: bir kez basınca yakındaki yanan hedefi söndürür; en az 50 su gerekir.
- **E**: bir kez basınca yakındaki söndürülmüş yangın yerine fidan diker. Başka yere fidan dikilmez.
- Bu iki eylem otomatik olmaz, oyuncu tuşa basar.
- Tek otomatik eylem: dron gölün üzerinde 2 saniye bekleyince su dolar.

## 4. Hedef ve oyun sonucu
- Başlangıç: su 0, puan 0, süre 120 sn, 3 yangın, 0 fidan.
- Gölde 2 sn bekleyince su 100'e dolar; göl dışına çıkınca bekleme sayacı sıfırlanır. Su doluyken dolum başlamaz.
- Söndürme: 50 su harcar, +100 puan. Fidan: +50 puan.
- Tuşu basılı tutmak veya aynı hedefe tekrar basmak yeniden ödül vermez.
- **Kazanma:** süre bitmeden 3 yangın da söndürülür ve 3 fidan da dikilir (en çok 450 puan).
- **Kaybetme:** süre biter. Süre ile son eylem aynı karede biterse kaybedilir.
- Oyun bitince eylemler durur. Yeniden başlatınca yangınlar aynı üç konumda yenilenir, fidanlar silinir, su ve puan 0, süre 120 olur.

## 5. Dünya ve görsel tarz
Temiz, renkli 3D hypercasual tarz. Tek küçük yeşil ada, mavi göl, turkuaz-beyaz dron, turuncu
alevler, açık yeşil fidanlar. Yuvarlatılmış basit geometri, düz renkli hafif mat yüzeyler,
yumuşak ışık ve tek sade gölge. Ağaçlar az sayıda koni/küre, kayalar basit yuvarlak formlar.
Dron, küçük gövde ve dört pervane halkasıyla tanınır. Renk uyumu, oran ve temiz kompozisyon öncelikli.
(Renkler için: [stil-rehberi.md](stil-rehberi.md))

## 6. Görünüm ve oynanacak cihaz
- Godot'da basit gerçek 3D geometri; dron sabit yükseklikte.
- Yaklaşık 20 × 20 birimlik tek alanın tamamını gösteren, yukarıdan eğimli **ortografik kamera**. Kamera dronu takip etmez, dönmez.
- Bilgisayar, klavye, yatay 16:9. Mobil görünüm isteniyor ama mobil yayın yok.
- Dron alanın dışına çıkamaz; ağaç ve kayaların üstünden geçebilir.

## 7. Mutlaka olsun veya olmasın
**Olsun:** Türkçe arayüz (su, süre, puan, hedef sayaçları); WASD/ok, Space ve E ipuçları; Başla,
sonuç, yeniden başlat ve ses aç/kapat. Pervane uğultusu, dolum, söndürme, fidan, düğme ve
kazanma/kaybetme sesleri koddan üretilip oyuna bağlansın. Su damlası ve kısa fidan büyüme
efekti. Geçersiz eylemde kısa açıklama ve hafif uyarı sesi.

**Olmasın:** Gerçekçi doku, yoğun duman, açık dünya, dış model paketi.

## Claude'un verdiği küçük kararlar (Modül 12'de değişebilir)
- "Yakındaki" = dronun yere izdüşümüne yatayda **2,5 birim** veya daha yakın hedef. Birkaç hedef varsa en yakını.
- Hareket hızı: saniyede yaklaşık 6 birim. Uçuş yüksekliği: 3 birim.
- Göl adanın bir köşesinde, 3 yangın birbirinden ve gölden uzak üç sabit konumda.
- Geçersiz eylem mesajları: "Su yetmiyor (en az 50)", "Yakında yangın yok", "Fidan sadece söndürülmüş yere dikilir".
- Mevcut 2D sürüm silinmez; 3D oyun yeni sahnede (scenes/oyun_3d.tscn) yapılır, menüdeki Başla ona bağlanır.

## ChatGPT görsel prompt 1: arayüzsüz konsept
```
Clean, colorful 3D hypercasual game concept art, no UI. A small green island seen from above at an angle with an orthographic camera (no perspective distortion), 16:9 landscape. A blue lake in one corner. A cute small turquoise-and-white drone with a compact body and four round propeller rings hovers at fixed height near the center. Three small orange flame fires on the grass, spread apart. A few low-poly cone and sphere trees, a few rounded grey rocks. Rounded simple geometry, flat soft matte colors, soft lighting with one simple shadow, no realistic textures, no smoke clouds, no text. Clean composition, the whole 20x20 play area visible, simple shapes that can be built in the Godot engine with primitive meshes.
```

## ChatGPT görsel prompt 2: arayüzlü oyun anı
```
Redesign the same scene as an in-game screenshot of the 3D hypercasual game "Yeşil Dron", same camera, colors, proportions and objects. Game moment: one fire is already extinguished and has a small light-green sapling, the drone hovers next to a second fire with water drops falling. Add a clean, rounded, readable Turkish UI: top-left counters "Su: 50/100", "Puan: 150", top-center "Süre: 84", top-right "Yangın: 1/3  Fidan: 1/3" and a small speaker (sound on/off) button. Bottom center small key hints: "WASD / Oklar: Uç   Space: Söndür   E: Fidan dik   Gölde 2 sn bekle: Su doldur". Soft white panels with rounded corners, dark green text, high contrast, 16:9 landscape. Keep it simple enough to build with Godot Control nodes.
```
