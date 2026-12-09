import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../models/product.dart';
import '../studio/studio_screen.dart';
import '../studio/turntable.dart';
import '../widgets/archive_theme.dart';
import '../widgets/catalog_widgets.dart';

const _categoryIcons = <String, IconData>{
  'Mobilya': Icons.chair_outlined,
  'Telefon': Icons.smartphone,
  'Ses': Icons.headphones_outlined,
  'Aydınlatma': Icons.light_outlined,
  'Aksesuar': Icons.watch_outlined,
  'Bilgisayar': Icons.laptop_mac_outlined,
  'Fotoğraf': Icons.photo_camera_outlined,
  'Giyim': Icons.checkroom_outlined,
  'Tablet': Icons.tablet_mac_outlined,
};

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.cart, required this.products});
  final Cart cart;
  final Future<List<Product>> products;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const ReyonMark(),
      titleSpacing: 18,
      actions: [
        IconButton(
          tooltip: 'Favorilerim',
          icon: const Icon(Icons.favorite_border_rounded),
          onPressed: () => Navigator.pushNamed(context, '/saved'),
        ),
        const ThemeButton(),
        CartButton(cart: cart),
        const SizedBox(width: 8),
      ],
    ),
    body: SafeArea(
      top: false,
      child: FutureBuilder<List<Product>>(
        future: products,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const EmptyState(Icons.error_outline, 'Mağaza yüklenemedi.');
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final items = snapshot.requireData;
          if (items.isEmpty)
            return const EmptyState(
              Icons.storefront_outlined,
              'Henüz ürün yok.',
            );
          final featuredIds = [25, 1, 21];
          final display = [
            for (final id in featuredIds) ...items.where((p) => p.id == id),
          ];
          final picks = [
            for (final id in [17, 24, 27, 28, 2, 23, 26, 8])
              ...items.where((p) => p.id == id),
          ];
          final categories = items.map((p) => p.category).toSet();
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: LayoutBuilder(
                builder: (context, box) {
                  final gap = box.maxWidth >= 720 ? 24.0 : 14.0;
                  final columns = box.maxWidth >= 960
                      ? 4
                      : box.maxWidth >= 680
                      ? 3
                      : box.maxWidth >= 299
                      ? 2
                      : 1;
                  final width =
                      (box.maxWidth - 2 * gap - (columns - 1) * 12) / columns;
                  final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
                  return ListView(
                    padding: EdgeInsets.fromLTRB(gap, 5, gap, 28),
                    children: [
                      Semantics(
                        button: true,
                        child: Material(
                          color: context.colors.surfaceContainer,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                            side: BorderSide(
                              color: context.colors.outlineVariant,
                            ),
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(15),
                            onTap: () =>
                                Navigator.pushNamed(context, '/search'),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.search,
                                    color: context.colors.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Ürün veya kategori ara',
                                      style: TextStyle(
                                        color: context.colors.onSurfaceVariant,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                  const Icon(Icons.arrow_forward, size: 17),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final category in {
                              ..._categoryIcons.keys.where(categories.contains),
                              ...categories,
                            })
                              Padding(
                                padding: const EdgeInsets.only(right: 7),
                                child: ActionChip(
                                  avatar: Icon(
                                    _categoryIcons[category] ??
                                        Icons.grid_view_outlined,
                                    size: 17,
                                    color: context.colors.primary,
                                  ),
                                  label: Text(category),
                                  onPressed: () => Navigator.pushNamed(
                                    context,
                                    '/catalog',
                                    arguments: category,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _ShopWindow(
                        products: display.isEmpty ? [items.first] : display,
                        cart: cart,
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Öne çıkanlar',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -1.1,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () =>
                                Navigator.pushNamed(context, '/catalog'),
                            label: Text('Tüm ${items.length} ürün'),
                            icon: const Icon(Icons.arrow_forward, size: 16),
                            iconAlignment: IconAlignment.end,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: picks.isEmpty ? items.length : picks.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 12,
                          mainAxisExtent:
                              width.clamp(105, 200).toDouble() +
                              125 +
                              (scale - 1).clamp(0, 3) * 90,
                        ),
                        itemBuilder: (_, index) => ProductTile(
                          product: (picks.isEmpty ? items : picks)[index],
                          cart: cart,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    ),
  );
}

class _ShopWindow extends StatefulWidget {
  const _ShopWindow({required this.products, required this.cart});
  final List<Product> products;
  final Cart cart;
  @override
  State<_ShopWindow> createState() => _ShopWindowState();
}

class _ShopWindowState extends State<_ShopWindow> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    final p = widget.products[index];
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tone = switch (p.category) {
      'Mobilya' => const Color(0xffffd77a),
      'Telefon' => const Color(0xffc1dbef),
      _ => const Color(0xffd0dd9d),
    };
    final ground = dark
        ? Color.lerp(tone, const Color(0xff18241f), .80)!
        : tone;
    final text = dark ? const Color(0xfffaf8ee) : const Color(0xff18261e);
    const light = Color(0xfff4f7e9);
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: ColoredBox(
        color: ground,
        child: DefaultTextStyle.merge(
          style: TextStyle(color: text),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 12, 14),
            child: LayoutBuilder(
              builder: (context, box) {
                final wide = box.maxWidth > 580;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.storefront_outlined, size: 17, color: text),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Mağaza vitrini',
                            style: TextStyle(
                              color: text,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (widget.products.length > 1) ...[
                          IconButton(
                            tooltip: 'Önceki vitrin ürünü',
                            onPressed: () => setState(
                              () =>
                                  index = (index - 1) % widget.products.length,
                            ),
                            icon: Icon(Icons.chevron_left, color: text),
                          ),
                          IconButton(
                            tooltip: 'Sonraki vitrin ürünü',
                            onPressed: () => setState(
                              () =>
                                  index = (index + 1) % widget.products.length,
                            ),
                            icon: Icon(Icons.chevron_right, color: text),
                          ),
                        ],
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          flex: wide ? 4 : 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.category,
                                style: TextStyle(color: text, fontSize: 13),
                              ),
                              const SizedBox(height: 4),
                              InkWell(
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  '/product',
                                  arguments: p,
                                ),
                                child: Text(
                                  p.name,
                                  style: TextStyle(
                                    color: text,
                                    fontSize: wide ? 46 : 27,
                                    height: 1.08,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: wide ? -2 : -1.2,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                priceLabel(p.price),
                                style: TextStyle(
                                  color: text,
                                  fontSize: wide ? 25 : 20,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          flex: wide ? 7 : 6,
                          child: SizedBox(
                            height: wide ? 208 : 149,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Positioned.fill(
                                  child: Center(
                                    child: FractionallySizedBox(
                                      widthFactor: .92,
                                      heightFactor: .85,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: dark
                                              ? Colors.white.withValues(
                                                  alpha: .07,
                                                )
                                              : light.withValues(alpha: .6),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned.fill(
                                  child: AnimatedSwitcher(
                                    duration:
                                        MediaQuery.disableAnimationsOf(context)
                                        ? Duration.zero
                                        : const Duration(milliseconds: 220),
                                    child: StudioStage(
                                      key: ValueKey(p.id),
                                      product: p,
                                      editorial: true,
                                      dual: p.id == 1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      children: [
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xff174d37),
                            foregroundColor: Colors.white,
                            side: dark
                                ? const BorderSide(color: Color(0xff84ac8c))
                                : null,
                          ),
                          onPressed: () =>
                              addFromShelf(context, widget.cart, p),
                          icon: const Icon(Icons.add_shopping_cart, size: 17),
                          label: const Text('Sepete ekle'),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: text,
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: () => StudioScreen.open(context, p),
                          icon: const Icon(Icons.view_in_ar_outlined, size: 17),
                          label: const Text('3B incele'),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
