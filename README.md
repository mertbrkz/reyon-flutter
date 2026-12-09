# Reyon

Reyon, teknoloji ve ev ürünlerini bir araya getiren yerel bir Flutter demo mağazasıdır. Dokuz kategoride 14 ürünün fiyatını görebilir, karttan sepete ekleyebilir ve ürünleri 3B inceleyebilirsin.

[GitHub reposu](https://github.com/mertbrkz/reyon-flutter)

## Çalıştırma

Flutter 3.41.7 ve Dart 3.11.5 kullanıldı. Android hedefi için Android SDK ve bir emülatör veya USB hata ayıklaması açık cihaz gerekir.

~~~sh
flutter pub get
flutter devices
flutter run -d <cihaz-kimliği>
flutter analyze
flutter test
~~~

Tarayıcı önizlemesi için `flutter run -d chrome`, yerel çizim motorunu içeren web paketi için `flutter build web --release --no-web-resources-cdn` kullanılabilir. Android paketi `flutter build apk --release` ile oluşturulur. Windows’ta Gradle proje yolundaki ASCII dışı karakterleri reddederse derleme için ASCII karakterli bir klasör kullanın.

## Kullanım

- Ana sayfadaki aramadan ürün adı veya kategori yaz. Kategori düğmeleri o reyonu, **Tüm 14 ürün** mağazanın tamamını açar.
- Vitrindeki **Sepete ekle** düğmesi ve kartların yanındaki sepet simgesi aynı sepeti günceller. Adetleri sepet ekranından değiştir. Vitrindeki ürünün adına dokunarak detayını açabilirsin.
- **3B incele** tam ekranda serbest kamerayı açar. Sürükleyerek döndür, iki parmak veya + / − ile yaklaş. Sağ üst düğme ürüne özel ayrıntıya odaklanır. Sandalye, kanepe, kronograf ve ayakkabıda **Kaplama** menüsü malzemeyi değiştirir.
- Detay ekranındaki kalp ürünü **Favorilerim** bölümüne kaydeder. **Görünüm** menüsünde Gündüz, Gece ve Sistem teması vardır. Favoriler ve tema Android ve web üzerinde yerel olarak saklanır. Sepet açık oturum süresince korunur.
- İlk altı ürünün detayında özgün fotoğraf bulunur. Yeni sekiz ürünün sabit stüdyo görseli doğrudan kendi modelinden alınmıştır.

Modeller, dokular, yazı tipleri ve ışık haritası paketle gelir. WebGL 2 destekleyen Android WebView ve tarayıcılarda gerçek GLB modeli gösterilir. WebGL kullanılamadığında 24 açılı önizleme döndürme ve yakınlaştırmayı destekler. Serbest kamera ve kaplama seçimi canlı model gerektirir.

## Ekran görüntüleri

Android emülatöründe 1080 × 2340 çözünürlükte alındı. Görüntüyü tam boyutta açmak için üzerine tıklayın.

| Gündüz vitrini | Gece vitrini |
| --- | --- |
| <a href="screenshots/android/01-vitrin-gunduz.png"><img src="screenshots/android/01-vitrin-gunduz.png" width="240" alt="Reyon ana ekranı, gündüz teması"></a> | <a href="screenshots/android/02-vitrin-gece.png"><img src="screenshots/android/02-vitrin-gece.png" width="240" alt="Reyon ana ekranı, gece teması"></a> |

| Ürün detayı, gündüz | Ürün detayı, gece |
| --- | --- |
| <a href="screenshots/android/03-urun-detayi-gunduz.png"><img src="screenshots/android/03-urun-detayi-gunduz.png" width="240" alt="iPhone 15 Pro ürün detayı, gündüz teması"></a> | <a href="screenshots/android/04-urun-detayi-gece.png"><img src="screenshots/android/04-urun-detayi-gece.png" width="240" alt="iPhone 15 Pro ürün detayı, gece teması"></a> |

| Kronograf, 360° görünüm | Kronograf, yakın plan |
| --- | --- |
| <a href="screenshots/android/05-kronograf-360.png"><img src="screenshots/android/05-kronograf-360.png" width="240" alt="Kronografın Gece altını kaplamasıyla 360 derece görünümü"></a> | <a href="screenshots/android/06-kronograf-yakin-plan.png"><img src="screenshots/android/06-kronograf-yakin-plan.png" width="240" alt="Kronografın kadranı ve gövdesi, yakın plan"></a> |

| Sepet |
| --- |
| <a href="screenshots/android/07-sepet.png"><img src="screenshots/android/07-sepet.png" width="240" alt="Sepette Kronograf, adet kontrolleri ve toplam tutar"></a> |

## Kaynaklar

İlk altı kaydın verileri ve fotoğrafları WantAPI'den uyarlanmıştır. Diğer sekiz kayıt Khronos koleksiyonundaki modeller için hazırlanmıştır. Fiyatlar eğitim amaçlı demo değerleridir. [WantAPI](https://wantapi.com/products.php) · [3B kaynaklar ve lisanslar](docs/3B-Kaynaklar.md)

[Ekran akışı](docs/Ekran-Akisi.md) · [Portföy envanteri](Envanter.md)
