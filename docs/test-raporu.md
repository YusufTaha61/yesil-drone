# Yeşil Drone: Test Raporu (Modül 10)

**Sürüm:** 0.10 (GitHub'daki "Modül 10" commit'i)
**Test ortamı:** Windows 11 dizüstü, Godot 4.7.2 editöründen çalıştırma (F5 / ▶ "Projeyi Çalıştır"), 1152x648 pencere, klavye.
**Ortak başlangıç:** Oyun ana menüden açılır, "Başla" ile oyun sahnesine girilir. Bu anda: Puan 0, Su 0 / 3, Süre 60, drone ekranın ortasında, göl sol altta.

> Gözlem sütununa yalnızca gerçekten görülen yazılır. Denenmeyen satıra "denenmedi" yazılır.

| # | Kapsam | Başlangıç durumu | Adımlar | Beklenen sonuç | Gerçek gözlem |
|---|---|---|---|---|---|
| T1 | Başlangıç | Ana menü açık | 1) Projeyi çalıştır. 2) "Başla"ya tıkla. 3) Hiçbir tuşa basmadan 3 sn bekle. | Oyun sahnesi açılır. HUD: Puan 0, Su 0 / 3, Süre 60'tan geri sayar (57 civarı). Sağ üstteki 3 damla gri. İpucu: "Ok tuşlarıyla uç...". Drone ortada durur. | Beklendiği gibi; sorun görülmedi (Yusuf, 29.11.2026). |
| T2 | Normal tur (dolum + sulama) | Ortak başlangıç, Su 0 | 1) Ok/WASD ile drone'u göle götür. 2) Gölün içinde 2 sn bekle. 3) Gölden çık, Boşluk'a 1 kez bas. | 2 sn sonra "Depo doldu!", dolum sesi 1 kez çalar, drone kısa mavi parlar, Su 3 / 3, 3 damla beyaz. Boşluk sonrası Su 2 / 3, Puan 10, "Ağaç sulandı! +10 puan". | Beklendiği gibi; sorun görülmedi (Yusuf, 29.11.2026). |
| T3 | Boş kaynak (su yokken sula) | Ortak başlangıç, Su 0 | 1) Göle gitmeden Boşluk'a 3 kez bas. | Her basışta "Depo boş! Önce gölden su al." Puan 0, Su 0 / 3 kalır, ses yok. | Beklendiği gibi; sorun görülmedi (Yusuf, 29.11.2026). |
| T4 | Tekrar eylem (dolu depoyu yine doldur / erken çık) | T2'deki dolumdan hemen sonra, Su 3 / 3 | 1) Gölde 3 sn daha bekle. 2) Göl dışına çık, 1 kez sula (Su 2). 3) Göle gir, 1 sn bekleyip çık. | Adım 1: "Depo zaten dolu!", ses tekrar çalmaz, su 3'te kalır. Adım 3: "Erken çıktın, dolum sıfırlandı.", Su 2 / 3 kalır, ses yok. | Beklendiği gibi; sorun görülmedi (Yusuf, 29.11.2026). |
| T5a | Bitiş: kazanma | Ortak başlangıç | 1) Dolum + 3 sulama döngüsünü tekrarla (4 dolum, 10 sulama). 2) Puan 100 olunca Boşluk'a bir daha bas. | Puan 100'de "Kazandın! Menü için Esc". Süre durur. Sonraki Boşluk puanı değiştirmez (100'de kalır). | Beklendiği gibi; sorun görülmedi (Yusuf, 29.11.2026). |
| T5b | Bitiş: kaybetme | Ortak başlangıç | 1) Hiçbir şey yapmadan 60 sn bekle. 2) Süre 0 olunca Boşluk'a bas, göle git. | Süre 0'da "Süre bitti! Kaybettin. Menü için Esc". Süre eksiye düşmez. Boşluk ve göl artık bir şey değiştirmez. | Beklendiği gibi; sorun görülmedi (Yusuf, 29.11.2026). |
| T6 | Yeniden başlama | T5a veya T5b bitmiş oyun (Puan > 0 veya Süre 0) | 1) Esc'e bas. 2) Ana menüde "Başla"ya tıkla. | Ana menüye dönülür. Yeni oyunda her şey sıfırdan: Puan 0, Su 0 / 3, Süre 60, drone ortada, damlalar gri. Önceki turdan değer kalmaz. | Beklendiği gibi; sorun görülmedi (Yusuf, 29.11.2026). |

## Sınırları nasıl denedik
- **Ekran kenarı:** drone'u dört kenara da uzun süre sür; ekrandan çıkmamalı.
- **Göl kenarı:** dolum drone'un merkez noktasına bakar; kenarda yarım içerideyken dolum sayacı başlayıp başlamadığına bak.
- **Çapraz hız:** iki ok tuşuna birlikte basınca drone daha hızlı gitmemeli (yön normalize ediliyor).

## Kod incelemesiyle bulunan ve düzeltilen hata
- **Süre biterken gölde olmak:** Süre 0 olduğu karede kod durmuyordu; drone gölün içindeyse "Süre bitti! Kaybettin." yazısının üstüne "Su dolduruluyor..." yazılıyordu ve aynı karede Boşluk'a basılırsa puan hâlâ artabiliyordu. Düzeltme: `oyun.gd` içinde `bitir()` çağrısından sonra `return` eklendi. Tekrar testi: T5b'yi drone gölün içindeyken uygula; "Süre bitti!" ekranda kalmalı. Gözlem: düzeltmeden sonra denendi, sorun görülmedi.

## Bilinen eksikler (bu sürümde)
- Ağaçlar henüz yok: "sula" her yerde çalışıyor, belirli bir ağaca gitmek gerekmiyor.
- Oyun içinde "Yeniden başla" düğmesi yok; yeniden başlama Esc → Başla ile.
- Su damlası ikonlarının yeri oyun açılırken pencere genişliğine göre bir kez hesaplanıyor; oyun sırasında pencere büyütülürse damlalar sağ köşede kalmayabilir.
