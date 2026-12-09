# Mobil Uygulama Geliştirme - Android ve iOS

**Mert Alp Barakazı · Reyon**

## Amaç ve kapsam

Reyon, tasarım ve teknoloji ürünlerinin malzemelerini yakından incelemek için hazırlanmış bir Flutter kataloğudur. 14 yerel ürün, kategori ve fiyat sıralaması, ürün veya kategori adıyla arama, favoriler ve adet yönetimli demo sepeti içerir. Altı teknoloji ürünü WantAPI verilerinden uyarlanmıştır. Sekiz tasarım nesnesinin modelleri, izinleri ve yazarları ayrıca belgelenmiştir. [Model kaynakları](docs/3B-Kaynaklar.md)

## Uygulama ve tasarım

Yerel JSON kayıtları Product modeliyle okunur. Vitrindeki ürün seçimi, ürüne özel kapak rengini ve 3B sahneyi değiştirir. Ana sayfadaki kategori düğmeleri ilgili reyonu açar. Vitrin ve ürün kartlarından doğrudan sepete eklenebilir. Bir karta dokununca seçilen Product nesnesi detay rotasına iletilir. Favoriler ve görünüm tercihi Android ve web üzerinde yerel olarak saklanır. Demo sepeti açık oturum boyunca korunur. [Ekran akışı](docs/Ekran-Akisi.md)

Serbest kamera, ürünün çevresinde dönme, yakınlaştırma, sabit kamera açıları ve ürüne özel ayrıntı hedefi sunar. Dört modelde alternatif kaplamalar seçilebilir. Donanım WebGL 2 sunmadığında, aynı modelden üretilen 24 açılı görüntülerle yatay döndürme ve yakınlaştırma kullanılabilir.

## Proje dosyaları ve test

- [GitHub reposu](https://github.com/mertbrkz/reyon-flutter)
- [Çalıştırma ve Android APK derleme adımları](README.md#çalıştırma)

Mağaza testleri, kategori adıyla arama, fiyat sıralaması, karttan hızlı ekleme, sepet tutarı ve geri gezinme akışlarını kapsar. Model testleri, yerel 3B dosyaları ve sürükleme davranışını kontrol eder.

Reyon 1.2.0 sürümünde üç Flutter testi geçti ve statik analiz sorun bildirmedi. Android 16 emülatöründe sepet toplamı, favoriler, kategori filtresi, tema geçişi ve 3B yakın plan doğrulandı. Mağaza Chrome üzerinde dört ekran genişliğinde açıldı. Test edilen web akışı yalnızca yerel kaynakları kullandı.

## Ekran görüntüleri

[Android ekran görüntüleri](README.md#ekran-görüntüleri), gündüz ve gece temalarını, ürün detayını, kronografın 360° ve yakın plan görünümlerini ve sepeti gösterir.

- [Ürün listesi](screenshots/studyo/katalog.png)
- [Favoriler](screenshots/studyo/seckim.png)
