# Yeşil Drone

Yangın çıkmış küçük bir adayı bir dronla kurtardığın kısa bir 3D oyun. Gölden su al, yangınları söndür, yanan yerlere fidan dik. Hepsini 120 saniye içinde yaparsan ada yeniden yeşerir.

Oyunu **Godot 4.7** ve **GDScript** ile, GameUp Türkiye'nin "Yapay zekâyla oyun geliştirme" ileri seviye eğitimini takip ederek yaptım. Her modülün işi ayrı bir commit olarak duruyor.

![Oynanış](docs/ekran/oynanis.gif)

## Ekran görüntüleri

| Oynanış | Kazandın ekranı |
|---|---|
| ![3D oynanış](docs/ekran/oyun3d_oynanis.png) | ![Kazandın ekranı](docs/ekran/oyun3d_kazandin.png) |
| **Başlangıç** | **Ana menü** |
| ![Başlangıç paneli](docs/ekran/oyun3d_baslangic.png) | ![Ana menü](docs/ekran/menu.png) |

İlk modüllerde yaptığım 2D sürüm de menüden açılabiliyor:

![2D sürüm](docs/ekran/oyun2d.png)

## Nasıl oynanır

**Amaç:** 120 saniyede adadaki 3 yangını söndür ve her birinin yerine fidan dik.

1. Dronla gölün üstüne git ve 2 saniye bekle. Su deposu 100'e dolar.
2. Bir yangının yanına uç ve **Space**'e bas. Yangın söner (50 su harcar, +100 puan).
3. Söndürdüğün yerde **E**'ye bas. Fidan dikilir (+50 puan).
4. 3 yangın ve 3 fidan tamamlanınca kazanırsın. Süre biterse kaybedersin.

| Tuş | Ne yapar |
|---|---|
| WASD / Ok tuşları | Uç |
| Space | Yakındaki yangını söndür |
| E | Söndürülmüş yere fidan dik |
| Enter | Oyunu başlat / yeniden başlat |
| Esc | Ana menüye dön |

En yüksek puan 450'dir (3 × 100 + 3 × 50).

## Çalıştırma

1. [Godot 4.7](https://godotengine.org/download)'yi indir (standart sürüm, .NET gerekmez).
2. Bu repoyu indir: yeşil **Code** düğmesi → **Download ZIP**, ya da `git clone https://github.com/YusufTaha61/yesil-drone.git`
3. Godot'da **İçe Aktar** → klasördeki `project.godot` dosyasını seç.
4. **F5** (ya da sağ üstteki ▶) ile çalıştır. Oyun ana menüden açılır.

## Proje yapısı

```
scenes/
  ana_menu.tscn     Ana menü (Başla, 2D Sürüm, Çık)
  oyun_3d.tscn      3D oyun (asıl oyun)
  oyun.tscn         2D sürüm
  dron.tscn         2D dron
  sahne_3d.tscn     Modül 9'daki 3D deneme sahnesi
scripts/
  oyun_3d.gd        3D oyunun tamamı: ada, göl, yangınlar, dron, kamera, arayüz, sesler
  ana_menu.gd       Menü düğmeleri
  oyun.gd, dron.gd  2D sürüm
  sahne_3d.gd       3D deneme
assets/             2D sürümün görselleri ve sesi
docs/               Plan, tasarım belgesi, test raporu, kaynaklar, yapay zekâ beyanı
```

3D oyundaki her şey (modeller, ışık, arayüz, ses efektleri) `oyun_3d.gd` içinde koddan kuruluyor. Dışarıdan hazır model ya da ses kullanılmadı.

## Geliştirme süreci

Oyun, eğitimin 12 modülü boyunca adım adım büyüdü:

| Modül | Konu | Oyuna katkısı |
|---|---|---|
| 1 | Yapay zekâyla oyun geliştirmeye başla | Godot kurulumu, boş proje |
| 2 | Yapay zekâyla çalışma yöntemi | Net istek yazma yöntemi |
| 3 | Godot'yu tanı | İlk dron sahnesi |
| 4 | Programlamanın temelleri: GDScript | Drona ilk betik (hız, puan) |
| 5 | Tasarımdan plana | [Oyun planı](docs/oyun-plani.md) |
| 6 | Deneyim ve arayüz tasarımı | Ana menü ve HUD |
| 7 | Mekanikler ve oyun hissi | Uçuş kontrolleri, gölden su doldurma |
| 8 | Görsel ve ses varlıkları | Sprite'lar, dolum sesi, [stil rehberi](docs/stil-rehberi.md) |
| 9 | Godot'da 3D | İlk 3D deneme sahnesi |
| 10 | Test, yayın ve sorumluluk | [Test raporu](docs/test-raporu.md), hata düzeltmesi |
| 11 | Fikri belgeye dönüştür | [Oyun tasarım belgesi](docs/oyun-fikrim.md) |
| 12 | Belgeden oynanabilir oyuna | 3D Yeşil Drone |

## Yapay zekâ kullanımı

Bu projede yapay zekâ (Claude, Anthropic) açıkça kullanıldı: kodun ve görsellerin önemli bir kısmını birlikte yazdık, kararları ve testleri ben yaptım. Ayrıntılar: [Yapay zekâ beyanı](docs/yapay-zeka-beyani.md) ve [Kaynaklar](docs/kaynaklar.md).

## Yapan

**Yusuf Taha** · [GitHub](https://github.com/YusufTaha61)
