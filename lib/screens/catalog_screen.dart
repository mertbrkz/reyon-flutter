import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/cart.dart';
import '../models/product.dart';
import '../widgets/catalog_widgets.dart';
import '../widgets/archive_theme.dart';
import '../preferences/archive.dart';

String _lower(String value) =>
    value.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({
    required this.products,
    required this.cart,
    this.savedOnly = false,
    this.startWithSearch = false,
    super.key,
  });
  final Future<List<Product>> products;
  final Cart cart;
  final bool savedOnly, startWithSearch;
  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final search = TextEditingController();
  String category = 'Tümü';
  String order = 'Ürün sırası';
  bool _initialized = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final argument = ModalRoute.of(context)?.settings.arguments;
    if (argument is String) category = argument;
    _initialized = true;
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.savedOnly ? 'Favorilerim' : 'Mağaza'),
      actions: [
        const ThemeButton(),
        CartButton(cart: widget.cart),
        const SizedBox(width: 10),
      ],
    ),
    body: SafeArea(
      child: FutureBuilder<List<Product>>(
        future: widget.products,
        builder: (context, snapshot) {
          if (snapshot.hasError)
            return const EmptyState(
              Icons.error_outline,
              'Katalog yüklenemedi.',
            );
          final items = snapshot.data;
          if (items == null)
            return const Center(child: CircularProgressIndicator());
          final saved = ArchiveScope.of(context).saved;
          final visible = widget.savedOnly
              ? items.where((p) => saved.contains(p.id)).toList()
              : items;
          if (widget.savedOnly && visible.isEmpty)
            return EmptyState(
              Icons.favorite_border,
              'Henüz favori ürünün yok.',
              action: TextButton(
                onPressed: () => Navigator.pushNamed(context, '/catalog'),
                child: const Text('Ürünlere göz at'),
              ),
            );
          final categories = ['Tümü', ...items.map((p) => p.category).toSet()];
          final filtered = visible
              .where(
                (p) =>
                    (category == 'Tümü' || category == p.category) &&
                    _lower(
                      '${p.name} ${p.category}',
                    ).contains(_lower(search.text.trim())),
              )
              .toList();
          if (order == 'Fiyat artan')
            filtered.sort((a, b) => a.price.compareTo(b.price));
          if (order == 'Fiyat azalan')
            filtered.sort((a, b) => b.price.compareTo(a.price));
          if (order == 'Ürün sırası')
            filtered.sort((a, b) => b.id.compareTo(a.id));
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final count = box.maxWidth >= 810
                        ? 4
                        : box.maxWidth >= 560
                        ? 3
                        : box.maxWidth >= 315
                        ? 2
                        : 1;
                    final scale =
                        MediaQuery.textScalerOf(context).scale(14) / 14;
                    return CustomScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.savedOnly
                                    ? 'Favori ürünlerin'
                                    : 'Tüm ürünler',
                                style: const TextStyle(
                                  fontSize: 33,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -1.5,
                                ),
                              ),
                              const SizedBox(height: 13),
                              TextField(
                                controller: search,
                                autofocus: widget.startWithSearch,
                                onChanged: (_) => setState(() {}),
                                textInputAction: TextInputAction.search,
                                decoration: InputDecoration(
                                  labelText: 'Ürün ara',
                                  prefixIcon: const Icon(Icons.search),
                                  suffixIcon: search.text.isEmpty
                                      ? null
                                      : IconButton(
                                          tooltip: 'Aramayı temizle',
                                          icon: const Icon(Icons.close),
                                          onPressed: () {
                                            search.clear();
                                            setState(() {});
                                          },
                                        ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (final c in categories)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          right: 7,
                                        ),
                                        child: ChoiceChip(
                                          label: Text(c),
                                          selected: c == category,
                                          onSelected: (_) =>
                                              setState(() => category = c),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 5,
                                  bottom: 10,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${filtered.length} ürün',
                                        style: TextStyle(
                                          color:
                                              context.colors.onSurfaceVariant,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    PopupMenuButton<String>(
                                      tooltip: 'Sıralamayı değiştir',
                                      initialValue: order,
                                      onSelected: (v) =>
                                          setState(() => order = v),
                                      itemBuilder: (_) => [
                                        for (final v in [
                                          'Ürün sırası',
                                          'Fiyat artan',
                                          'Fiyat azalan',
                                        ])
                                          PopupMenuItem(
                                            value: v,
                                            child: Text(v),
                                          ),
                                      ],
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                          horizontal: 4,
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.sort, size: 17),
                                            const SizedBox(width: 6),
                                            Text(order),
                                            const Icon(
                                              Icons.expand_more,
                                              size: 16,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (filtered.isEmpty)
                          SliverToBoxAdapter(
                            child: EmptyState(
                              Icons.search_off,
                              'Eşleşen ürün bulunamadı.',
                              action: TextButton(
                                onPressed: () {
                                  search.clear();
                                  setState(() => category = 'Tümü');
                                },
                                child: const Text('Filtreleri temizle'),
                              ),
                            ),
                          )
                        else
                          SliverToBoxAdapter(
                            child: GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(bottom: 18),
                              itemCount: filtered.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: count,
                                    mainAxisSpacing: 10,
                                    crossAxisSpacing: 10,
                                    mainAxisExtent:
                                        math.min(
                                          177,
                                          box.maxWidth / count * .65,
                                        ) +
                                        126 +
                                        (scale - 1).clamp(0, 3) * 70,
                                  ),
                              itemBuilder: (_, i) => ProductTile(
                                product: filtered[i],
                                cart: widget.cart,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}
