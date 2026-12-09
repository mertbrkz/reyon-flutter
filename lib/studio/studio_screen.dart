import 'package:flutter/material.dart';
import '../models/product.dart';
import 'surface.dart';

class StudioScreen extends StatelessWidget {
  const StudioScreen({required this.product, super.key});
  final Product product;
  static void open(BuildContext context, Product product) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => StudioScreen(product: product)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(product.name),
      actions: [
        IconButton(
          tooltip: 'Model bilgisi',
          icon: const Icon(Icons.info_outline),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Model bilgisi'),
              content: SingleChildScrollView(
                child: SelectableText(
                  product.credit.isNotEmpty
                      ? product.credit
                      : product.id == 1
                      ? 'Apple iPhone 15 Pro Max Black · polyman\n\nReyon için Pro gövde oranlarına uyarlandı. Dokular mobil kullanım için küçültüldü.\n\nCC BY 4.0 · creativecommons.org/licenses/by/4.0/\n\nsketchfab.com/3d-models/apple-iphone-15-pro-max-black-df17520841214c1792fb8a44c6783ee7'
                      : 'Bu temsili ürün modeli Reyon için oluşturuldu. Geometri, malzeme ve yüzey çizimleri uygulama paketinde yer alır.',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Kapat'),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: modelSurface(
              product,
              Theme.of(context).brightness == Brightness.dark,
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 10, 18, 10),
            child: Text(
              'Döndürmek için sürükle. Yaklaşmak için iki parmağını aç.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
    ),
  );
}
