import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mola_katalog/main.dart';
import 'package:mola_katalog/widgets/catalog_widgets.dart';
import 'package:mola_katalog/models/product.dart';

void main() {
  testWidgets('katalog, arama, doğru detay, rota dönüşü ve sepet', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final products = await Product.load();
      expect(products.length, 14);
      expect(products.map((p) => p.id).toSet().length, 14);
      for (final p in products) {
        expect(Product.fromJson(p.toJson()).image, p.image);
        final data = await rootBundle.load(p.image);
        expect(data.lengthInBytes, greaterThan(100));
      }
    });
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ReyonApp());
    await tester.runAsync(() async {
      for (
        var i = 0;
        i < 45 && find.text('Tüm 14 ürün').evaluate().isEmpty;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 35));
        await tester.pump();
      }
    });
    await tester.tap(find.text('Ürün veya kategori ara'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Giyim');
    await tester.pumpAndSettle();
    expect(find.text('1 ürün'), findsOneWidget);
    const shoe = 'Örgü koşu ayakkabısı';
    await tester.tap(find.byTooltip('$shoe sepete ekle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sepete git'));
    await tester.pumpAndSettle();
    expect(find.text('Toplam  110 USD'), findsOneWidget);
    await tester.tap(find.byTooltip('$shoe adedini azalt'));
    await tester.pumpAndSettle();
    expect(find.text('Sepetin boş.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Tüm 14 ürün'));
    await tester.tap(find.text('Tüm 14 ürün'));
    await tester.pump();
    await tester.runAsync(() async {
      await tester.pump();
      for (var i = 0; i < 30 && find.text('14 ürün').evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 30));
        await tester.pump();
      }
    });
    await tester.pumpAndSettle();
    expect(find.text('14 ürün'), findsOneWidget);
    await tester.tap(find.byTooltip('Sıralamayı değiştir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fiyat artan'));
    await tester.pumpAndSettle();
    final tiles = find.byType(ProductTile);
    expect(tester.widget<ProductTile>(tiles.first).product.price, 110);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Telefon'));
    await tester.pumpAndSettle();
    expect(find.text('2 ürün'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Pro');
    await tester.pumpAndSettle();
    expect(find.text('1 ürün'), findsOneWidget);
    expect(find.text('iPhone 15 Pro'), findsOneWidget);
    expect(find.text('iPhone 15'), findsNothing);
    await tester.enterText(find.byType(TextField), 'eşleşmez');
    await tester.pumpAndSettle();
    expect(find.text('Eşleşen ürün bulunamadı.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Pro');
    await tester.pumpAndSettle();
    await tester.tap(find.text('iPhone 15 Pro'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Titanyum gövde'), findsOneWidget);
    await tester.tap(find.text('Sepete ekle'));
    await tester.pumpAndSettle();
    expect(find.text('Sepette 1 adet'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sepet (1)'));
    await tester.pumpAndSettle();
    expect(find.text('iPhone 15 Pro'), findsOneWidget);
    expect(find.text('Toplam  999 USD'), findsOneWidget);
    await tester.tap(find.byTooltip('iPhone 15 Pro adedini azalt'));
    await tester.pumpAndSettle();
    expect(find.text('Sepetin boş.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
