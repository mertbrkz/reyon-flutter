import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../models/product.dart';
import '../studio/collection.dart';
import '../studio/studio_screen.dart';
import '../studio/turntable.dart';
import '../widgets/catalog_widgets.dart';
import '../widgets/archive_theme.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({required this.product, required this.cart, super.key});
  final Product product;
  final Cart cart;
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool photo = false;
  @override
  Widget build(BuildContext context) {
    final p = widget.product, cart = widget.cart;
    final hasModel = p.finish != null;
    final gallery = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: (MediaQuery.sizeOf(context).height * .34)
                .clamp(205, 355)
                .toDouble(),
            child: photo || !hasModel
                ? Padding(
                    padding: const EdgeInsets.all(12),
                    child: Image.asset(
                      p.image,
                      fit: BoxFit.contain,
                      semanticLabel: p.name,
                    ),
                  )
                : StudioStage(product: p),
          ),
        ),
        if (hasModel)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(
              spacing: 6,
              alignment: WrapAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text('360° görünüm'),
                  selected: !photo,
                  onSelected: (_) => setState(() => photo = false),
                ),
                ChoiceChip(
                  label: Text(
                    p.image == p.poster ? 'Stüdyo görseli' : 'Fotoğraf',
                  ),
                  selected: photo,
                  onSelected: (_) => setState(() => photo = true),
                ),
              ],
            ),
          ),
      ],
    );
    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          p.category,
          style: TextStyle(
            color: context.colors.primary,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          p.name,
          style: const TextStyle(
            fontSize: 34,
            letterSpacing: -1.5,
            fontWeight: FontWeight.w700,
            height: 1.12,
          ),
        ),
        const SizedBox(height: 13),
        Text(
          p.description,
          style: TextStyle(
            color: context.colors.onSurfaceVariant,
            fontSize: 16,
            height: 1.5,
          ),
        ),
        if (p.material.isNotEmpty) ...[
          const SizedBox(height: 18),
          const Divider(),
          const SizedBox(height: 8),
          Text(
            'YÜZEY VE MALZEME',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.4,
              color: context.colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(p.material, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
        if (hasModel) ...[
          const SizedBox(height: 13),
          OutlinedButton.icon(
            onPressed: () => StudioScreen.open(context, p),
            icon: const Icon(Icons.open_in_full, size: 16),
            label: const Text('3B stüdyoyu aç'),
          ),
        ],
        const SizedBox(height: 14),
        ListenableBuilder(
          listenable: cart,
          builder: (_, _) => Text(
            'Sepette ${cart.count(p)} adet',
            key: const ValueKey('detail-count'),
            style: TextStyle(
              color: context.colors.onSurfaceVariant,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ürün detayı'),
        actions: [
          SaveButton(p),
          const ThemeButton(),
          CartButton(cart: cart),
          const SizedBox(width: 10),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: LayoutBuilder(
                builder: (context, box) => box.maxWidth >= 700
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: gallery),
                          const SizedBox(width: 30),
                          Expanded(
                            flex: 4,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: info,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [gallery, const SizedBox(height: 15), info],
                      ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: context.colors.surfaceContainer,
            border: Border(
              top: BorderSide(color: context.colors.outlineVariant),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 995),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      priceLabel(p.price),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    icon: const Icon(Icons.add_shopping_cart, size: 18),
                    label: const Text('Sepete ekle'),
                    onPressed: () => addFromShelf(context, cart, p),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
