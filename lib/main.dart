import 'package:flutter/material.dart';
import 'models/cart.dart';
import 'models/product.dart';
import 'preferences/archive.dart';
import 'screens/cart_screen.dart';
import 'screens/catalog_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/home_screen.dart';
import 'widgets/archive_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = ArchiveSettings();
  await settings.restore();
  runApp(ReyonApp(settings: settings));
}

class ReyonApp extends StatefulWidget {
  const ReyonApp({super.key, this.settings});
  final ArchiveSettings? settings;
  @override
  State<ReyonApp> createState() => _ReyonAppState();
}

class _ReyonAppState extends State<ReyonApp> {
  final cart = Cart();
  late final settings = widget.settings ?? ArchiveSettings();
  late final products = Product.load();
  @override
  void dispose() {
    cart.dispose();
    if (widget.settings == null) settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ArchiveScope(
    settings: settings,
    child: ListenableBuilder(
      listenable: settings,
      builder: (_, _) => MaterialApp(
        title: 'Reyon',
        debugShowCheckedModeBanner: false,
        theme: archiveTheme(Brightness.light),
        darkTheme: archiveTheme(Brightness.dark),
        themeMode: settings.mode,
        routes: {
          '/': (_) => HomeScreen(cart: cart, products: products),
          '/catalog': (_) => CatalogScreen(cart: cart, products: products),
          '/search': (_) => CatalogScreen(
            cart: cart,
            products: products,
            startWithSearch: true,
          ),
          '/saved': (_) =>
              CatalogScreen(cart: cart, products: products, savedOnly: true),
          '/cart': (_) => CartScreen(cart: cart, products: products),
        },
        onGenerateRoute: (route) {
          final p = route.arguments;
          return MaterialPageRoute<void>(
            settings: route,
            builder: (_) => route.name == '/product' && p is Product
                ? DetailScreen(product: p, cart: cart)
                : Scaffold(
                    appBar: AppBar(),
                    body: const Center(child: Text('Sayfa bulunamadı.')),
                  ),
          );
        },
      ),
    ),
  );
}
