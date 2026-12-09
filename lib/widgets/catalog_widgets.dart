import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../models/product.dart';
import '../preferences/archive.dart';
import '../studio/collection.dart';
import 'archive_theme.dart';

class ReyonMark extends StatelessWidget {
  const ReyonMark({super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Image.asset(
        'assets/images/reyon-mark.png',
        width: 34,
        height: 34,
        excludeFromSemantics: true,
      ),
      const SizedBox(width: 8),
      const Text(
        'reyon',
        style: TextStyle(
          fontSize: 32,
          letterSpacing: -1.9,
          height: 1,
          fontWeight: FontWeight.w700,
        ),
      ),
    ],
  );
}

class ThemeButton extends StatelessWidget {
  const ThemeButton({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = ArchiveScope.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return PopupMenuButton<ThemeMode>(
      tooltip: 'Görünüm',
      initialValue: settings.mode,
      onSelected: settings.choose,
      icon: Icon(
        dark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
        size: 21,
      ),
      itemBuilder: (_) => [
        for (final option in const [
          (ThemeMode.system, 'Sistem teması', Icons.brightness_auto_outlined),
          (ThemeMode.light, 'Gündüz', Icons.light_mode_outlined),
          (ThemeMode.dark, 'Gece', Icons.dark_mode_outlined),
        ])
          PopupMenuItem(
            value: option.$1,
            child: Row(
              children: [
                Icon(option.$3, size: 19),
                const SizedBox(width: 12),
                Expanded(child: Text(option.$2)),
                if (settings.mode == option.$1)
                  const Icon(Icons.check, size: 18),
              ],
            ),
          ),
      ],
    );
  }
}

class SaveButton extends StatelessWidget {
  const SaveButton(this.product, {super.key});
  final Product product;
  @override
  Widget build(BuildContext context) {
    final settings = ArchiveScope.of(context);
    final saved = settings.saved.contains(product.id);
    final label = saved ? 'Favorilerden çıkar' : 'Favorilere ekle';
    void toggle() => settings.toggle(product.id);
    return Semantics(
      label: label,
      button: true,
      selected: saved,
      onTap: toggle,
      excludeSemantics: true,
      child: IconButton(
        tooltip: label,
        onPressed: toggle,
        icon: Icon(saved ? Icons.favorite : Icons.favorite_border),
      ),
    );
  }
}

class CartButton extends StatelessWidget {
  const CartButton({required this.cart, super.key});
  final Cart cart;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: cart,
    builder: (context, _) {
      final label = 'Sepet (${cart.size})';
      void open() => Navigator.pushNamed(context, '/cart');
      return Semantics(
        label: label,
        button: true,
        onTap: open,
        excludeSemantics: true,
        child: IconButton(
          tooltip: label,
          onPressed: open,
          icon: Badge(
            isLabelVisible: cart.size > 0,
            label: Text('${cart.size}'),
            child: const Icon(Icons.shopping_bag_outlined, size: 22),
          ),
        ),
      );
    },
  );
}

class ProductPicture extends StatelessWidget {
  const ProductPicture(this.product, {super.key});
  final Product product;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tone = product.finish?.accent ?? const Color(0xffb7c9db);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(
              dark ? const Color(0xff2c3340) : const Color(0xffecece7),
              tone,
              dark ? .14 : .18,
            )!,
            Color.lerp(
              dark ? const Color(0xff171e28) : const Color(0xffcbcecd),
              tone,
              .24,
            )!,
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Image.asset(
          product.poster,
          fit: BoxFit.contain,
          semanticLabel: product.name,
        ),
      ),
    );
  }
}

void addFromShelf(BuildContext context, Cart cart, Product product) {
  cart.add(product);
  final navigator = Navigator.of(context);
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text('${product.name} sepete eklendi.'),
        duration: const Duration(seconds: 2),
        action: SnackBarAction(
          label: 'Sepete git',
          onPressed: () => navigator.pushNamed('/cart'),
        ),
      ),
    );
}

class ProductTile extends StatelessWidget {
  const ProductTile({required this.product, required this.cart, super.key});
  final Product product;
  final Cart cart;

  @override
  Widget build(BuildContext context) {
    void open() => Navigator.pushNamed(context, '/product', arguments: product);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: InkWell(
              onTap: open,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: ProductPicture(product)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 10, 1),
                    child: Text(
                      product.category,
                      style: TextStyle(
                        fontSize: 12,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 1.12,
                        letterSpacing: -.35,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 3, 6, 5),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    priceLabel(product.price),
                    style: TextStyle(
                      color: context.colors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ListenableBuilder(
                  listenable: cart,
                  builder: (context, _) {
                    final count = cart.count(product);
                    return IconButton.filledTonal(
                      tooltip: '${product.name} sepete ekle',
                      onPressed: () => addFromShelf(context, cart, product),
                      icon: Badge(
                        isLabelVisible: count > 0,
                        label: Text('$count'),
                        child: const Icon(Icons.add_shopping_cart, size: 19),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState(this.icon, this.text, {this.action, super.key});
  final IconData icon;
  final String text;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 32, color: context.colors.primary),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17),
          ),
          if (action != null) action!,
        ],
      ),
    ),
  );
}
