import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mola_katalog/models/product.dart';
import 'package:mola_katalog/studio/collection.dart';
import 'package:mola_katalog/studio/turntable.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Her ürünün yerel 3B geometrisi, posteri ve açıları paketlenir',
    () async {
      final products = await Product.load();
      for (final product in products) {
        final finish = product.finish!;
        final glb = await rootBundle.load('assets/studio/${finish.file}.glb');
        expect(glb.getUint32(0, Endian.little), 0x46546c67);
        expect(glb.getUint32(8, Endian.little), glb.lengthInBytes);
        final length = glb.getUint32(12, Endian.little);
        final meta = jsonDecode(
          utf8.decode(glb.buffer.asUint8List(glb.offsetInBytes + 20, length)),
        );
        expect(meta['meshes'], isNotEmpty);
        for (final image in [finish.poster, finish.atlas]) {
          expect(
            (await rootBundle.load(image)).lengthInBytes,
            greaterThan(1000),
          );
        }
      }
    },
  );
  testWidgets(
    'Sürükleme bakış açısını değiştirir ve çift dokunma ilk açıya döner',
    (tester) async {
      const product = Product(
        id: 1,
        name: 'iPhone 15 Pro',
        category: 'Telefon',
        price: 999,
        description: '',
        image: 'assets/images/iphone.png',
      );
      await tester.pumpWidget(
        const MaterialApp(
          home: Center(
            child: SizedBox(
              width: 320,
              height: 280,
              child: StudioStage(product: product),
            ),
          ),
        ),
      );
      final view = find.bySemanticsLabel('iPhone 15 Pro, 360 derece görünüm');
      final initial = tester.getSemantics(view).value;
      await tester.drag(
        find.byKey(const ValueKey('turntable')),
        const Offset(115, 0),
      );
      await tester.pump();
      expect(tester.getSemantics(view).value, isNot(initial));
      await tester.tap(find.byKey(const ValueKey('turntable')));
      await tester.pump(const Duration(milliseconds: 90));
      await tester.tap(find.byKey(const ValueKey('turntable')));
      await tester.pumpAndSettle();
      expect(tester.getSemantics(view).value, initial);
    },
  );
}
