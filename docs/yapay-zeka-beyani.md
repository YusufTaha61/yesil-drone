# Yeşil Drone: Yapay Zekâ Katkı Beyanı

Bu proje GameUp Türkiye "Yapay zekâyla oyun geliştirme" ileri seviye eğitimi sırasında yapıldı. Yapay zekâ (Claude, Anthropic) bilinçli ve açık şekilde kullanıldı.

## Yapay zekânın yaptıkları
- **Kod:** `scripts/` altındaki GDScript dosyaları (dron.gd, oyun.gd, ana_menu.gd, sahne_3d.gd, oyun_3d.gd) Claude ile birlikte yazıldı; görevleri ve kuralları ben verdim, Claude kodu yazdı ve açıkladı.
- **Sahneler:** Bazı .tscn dosyaları Claude tarafından düzenlendi, bir kısmı editörde benim tarafımdan kuruldu.
- **Görsel ve ses:** Tüm sprite'lar ve dolum sesi Claude tarafından kodla (Python/Pillow, NumPy) üretildi. Ayrıntı ve istekler: `docs/kaynaklar.md`.
- **3D oyun (Modül 12):** 3D modeller, ışık, arayüz ve ses efektleri `oyun_3d.gd` içinde koddan üretiliyor; hazır model veya ses dosyası kullanılmadı.
- **README ve ekran görüntüleri:** README metni, ekran görüntüleri ve oynanış GIF'i Claude ile hazırlandı (`docs/ekran/`).
- **Belgeler:** Oyun planı, stil rehberi, test raporu ve bu beyanın taslakları Claude ile hazırlandı.

## Benim yaptıklarım
- Oyunun fikri, kurallar ve modül görevlerine göre ne yapılacağına karar vermek.
- Godot editöründe sahne kurma, düğümleri bağlama, oyunu çalıştırıp denemek.
- Testleri oynayarak uygulamak ve gözlemleri yazmak (`docs/test-raporu.md`).
- Sürüm takibi: GitHub'a modül modül commit ve push.

## Sorumluluk
- Üçüncü taraf (başkasına ait) görsel, ses veya kod kullanılmadı.
- Yapay zekânın ürettiği her şey oyunda denendi; hatalardan ve son halinden ben sorumluyum.
- Commit tarihleri değiştirilmedi; geçmiş gerçek çalışma sırasını gösterir.
