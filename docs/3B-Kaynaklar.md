# Reyon ürün stüdyosu

## iPhone 15 Pro

Vitrindeki siyah telefon **polyman** tarafından hazırlanan **Apple iPhone 15 Pro Max Black** modelinin uyarlamasıdır. Kaynak dosyanın içine gömülü yazar ve lisans bilgileri korunmuştur. Gövdenin genişlik ve yükseklik oranları iPhone 15 Pro'ya göre ölçeklendi. Doku çözünürlükleri mobil kullanım için azaltıldı. Posterler ve 24 açılı çevrimdışı görüntüler bu uyarlamadan alındı. Kameralar dahil küçük parçalar temsili olarak değerlendirilmelidir.

- [Modelin özgün yayını](https://sketchfab.com/3d-models/apple-iphone-15-pro-max-black-df17520841214c1792fb8a44c6783ee7)
- [polyman](https://sketchfab.com/Polyman_3D)
- [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/)
- [Kaynak GLB'nin dağıtıldığı depo](https://github.com/quentin-pla/phone-mockup-studio/tree/main/source)
- [iPhone 15 Pro ölçüleri](https://support.apple.com/en-us/111829)
- [iPhone 15 Pro Max ölçüleri](https://support.apple.com/en-us/111828)

## Diğer beş ürün

Pembe iPhone 15, MacBook Air 15″, iPad Air, Apple Watch Ultra 2 ve AirPods Pro için temsili modeller bu proje için üretildi. Kasa, düğme, kamera, ekran, tuş takımı, kordon ve kulaklık uçları ürünlere göre ayrı geometriler kullanır. Ekran desenleri, klavye ve kadran dokuları da yerel olarak oluşturuldu. Bunlar üreticinin CAD dosyaları değildir.

[Model üretim betiği](../tools/build_studio_models.py), Python, NumPy ve Pillow ile beş GLB'yi yeniden üretir. Uygulamayı çalıştırmak için Python gerekmez. Hazır modeller, posterler ve açılı görseller `assets/studio` içindedir.

## Görüntüleme ve yazı tipleri

Google'ın `@google/model-viewer` bileşeninin 4.2.0 sürümü, lisansı ve stüdyo ışık haritası pakette bulunur. Android WebView, paket içindeki dosyaları uygulamadan okur. Tarayıcı sürümü aynı dosyaları uygulamanın açıldığı adresten yükler. Serbest kamera WebGL 2 kullanır. Model yüklenirken veya WebGL kullanılamadığında aynı üründen alınmış 24 açıyla inceleme yapılabilir. [model-viewer](https://modelviewer.dev/) · [Paket lisansı](../assets/studio/model-viewer-LICENSE.txt)

Space Grotesk ve Flutter SDK'dan alınan Roboto yazı tipleri yerel olarak paketlenmiştir. [Space Grotesk lisansı](../assets/fonts/OFL.txt) · [Roboto lisansı](../assets/fonts/Roboto-LICENSE.txt)

Tarayıcıda özel simgeler için gereken Noto Sans Symbols dosyası uygulamayla birlikte sunulur. [Noto Sans Symbols lisansı](../web/fallback-fonts/NotoSansSymbols-LICENSE.txt)

## Tasarım koleksiyonu

Dokular mobil görüntüleme için yeniden kodlandı. Posterler ve çevrim dizileri yerel ışıkla yeniden üretildi. Kamera ve kronograf üzerindeki logoların hakları kaynak sayfalarında belirtilir.

| Ürün | Model kaynağı | Tasarımcı / kaynak | Lisans |
|---|---|---|---|
| Taşınabilir radyo | [BoomBox](https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/BoomBox) | Microsoft | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |
| Körüklü kamera | [AntiqueCamera](https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/AntiqueCamera) | Maximillan Kamps / UX3D | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |
| Dokuma sandalye | [SheenChair](https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/SheenChair) | Eric Chadwick / Wayfair | [CC0](https://creativecommons.org/publicdomain/zero/1.0/) |
| Atölye apliği | [AnisotropyBarnLamp](https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/AnisotropyBarnLamp) | Eric Chadwick / Wayfair | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Kadife kanepe | [GlamVelvetSofa](https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/GlamVelvetSofa) | Eric Chadwick / Wayfair | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Prizma lamba | [IridescenceLamp](https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/IridescenceLamp) | Eric Chadwick / Wayfair | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Örgü koşu ayakkabısı | [MaterialsVariantsShoe](https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/MaterialsVariantsShoe) | Shopify | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
| Kronograf | [ChronographWatch](https://github.com/KhronosGroup/glTF-Sample-Assets/tree/main/Models/ChronographWatch) | Eric Chadwick / Darmstadt Graphics Group | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) |
