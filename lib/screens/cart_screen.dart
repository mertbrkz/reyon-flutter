import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../models/product.dart';
import '../widgets/catalog_widgets.dart';
import '../widgets/archive_theme.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({required this.cart, required this.products, super.key});
  final Cart cart;
  final Future<List<Product>> products;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sepet')),
    body: SafeArea(
      child: FutureBuilder<List<Product>>(
        future: products,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const EmptyState(
              Icons.error_outline,
              'Katalog yüklenemedi.',
            );
          final items = snapshot.data;
          if (items == null)
            return const Center(child: CircularProgressIndicator());
          return ListenableBuilder(
            listenable: cart,
            builder: (_, _) {
              final selected = items.where((p) => cart.count(p) > 0).toList();
              if (selected.isEmpty)
                return EmptyState(
                  Icons.shopping_bag_outlined,
                  'Sepetin boş.',
                  action: FilledButton(
                    onPressed: () => Navigator.popUntil(
                      context,
                      (r) => r.settings.name == '/catalog' || r.isFirst,
                    ),
                    child: const Text('Alışverişe dön'),
                  ),
                );
              final total = selected.fold(
                0,
                (sum, p) => sum + p.price * cart.count(p),
              );
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 780),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                        child: Text(
                          'Sepetim · ${cart.size} ürün',
                          style: const TextStyle(
                            fontSize: 27,
                            letterSpacing: -1.2,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: selected.length,
                          itemBuilder: (context, i) {
                            final p = selected[i];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 9),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: SizedBox.square(
                                        dimension: 67,
                                        child: ProductPicture(p),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            p.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 17,
                                            ),
                                          ),
                                          Text(
                                            priceLabel(p.price),
                                            style: TextStyle(
                                              color: context
                                                  .colors
                                                  .onSurfaceVariant,
                                            ),
                                          ),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                tooltip:
                                                    '${p.name} adedini azalt',
                                                onPressed: () => cart.remove(p),
                                                icon: const Icon(
                                                  Icons.remove_circle_outline,
                                                  size: 19,
                                                ),
                                              ),
                                              Text(
                                                '${cart.count(p)}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              IconButton(
                                                tooltip:
                                                    '${p.name} adedini artır',
                                                onPressed: () => cart.add(p),
                                                icon: const Icon(
                                                  Icons.add_circle_outline,
                                                  size: 19,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: context.colors.outlineVariant,
                            ),
                          ),
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          'Toplam  ${priceLabel(total)}',
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    ),
  );
}
