# Yeşil Drone: Tek Sayfalık Oyun Planı (Taslak v1)

## Rol, hedef, çekirdek döngü
- **Oyuncunun rolü:** Kuruyan bir ormanı kurtarmaya çalışan yeşil drone'u yönetir.
- **Tek ana hedef:** Süre bitmeden yeterli sayıda kuru ağacı sulamak.
- **Çekirdek döngü (4 eylem):**
  1. Uç (ok tuşları / WASD ile hareket et)
  2. Gölün üstünde dur, su doldur
  3. Kuru ağacın üstüne uç
  4. Sula, puan kazan, tekrar suya dön

## Başlangıç değerleri
| Değer | Başlangıç |
|---|---|
| Hız | 300 px/sn |
| Su deposu | 0 / 3 (kapasite 3) |
| Puan | 0 |
| Süre | 60 sn |
| Sulama maliyeti | 1 su |
| Ödül | Ağaç başına +10 puan |

- **Kazanma:** Süre bitmeden 100 puana ulaşmak (10 ağaç).
- **Kaybetme:** 100 puana ulaşmadan sürenin bitmesi.

## Geçerli ve geçersiz eylem
- **Geçerli:** Depoda 2 su varken kuru ağacı sula → su 2→1, puan +10, ağaç yeşillenir.
- **Geçersiz:** Depo 0 iken sulamaya çalış → hiçbir şey olmaz. Su 0, puan aynı, ağaç kuru kalır.
- (Depo 3/3 iken su doldurmak da değeri değiştirmez: su 3 kalır.)

## İlk sürüm kapsamı
- **Var:** 2D tek seviye, drone hareketi, göl, kuru ağaçlar, su deposu, puan, geri sayım, kazan/kaybet ekranı.
- **Yok:** Birden fazla seviye, düşmanlar, yükseltmeler, kayıt sistemi, çok oyunculu mod.

## Mekanik → davranış → hedeflenen deneyim
- **Mekanik:** Depo sadece 3 su alıyor.
- **Davranış:** Oyuncu göle sık dönmek zorunda; en yakın ağaçları sırayla planlar.
- **Hedeflenen deneyim:** Süre baskısı altında küçük, akıllı rota kararları vermenin keyfi.

## Kâğıt üzerinde kısa tur hesabı
1. Başlangıç: su 0, puan 0, süre 60.
2. Göle uç, 3 su doldur → su 3. (süre ≈ 55)
3. 3 ağaç sula → su 0, puan 30. (süre ≈ 45)
4. Tekrar doldur + 3 ağaç → puan 60. (süre ≈ 30)
5. Tekrar doldur + 3 ağaç → puan 90. (süre ≈ 15)
6. Doldur + 1 ağaç → puan 100, KAZANDIN. (süre ≈ 7)

Hedef: iyi rota çizen oyuncu birkaç saniye farkla kazanır; dağınık oynayan süreye yetişemez. (Bu bir hedeftir, oyuncu testi yapılmadı.)
