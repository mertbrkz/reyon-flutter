import 'package:flutter/foundation.dart';
import 'product.dart';

class Cart extends ChangeNotifier {
  final Map<int, int> _counts = {};

  int count(Product p) => _counts[p.id] ?? 0;
  int get size => _counts.values.fold(0, (total, n) => total + n);

  void add(Product p) {
    _counts.update(p.id, (n) => n + 1, ifAbsent: () => 1);
    notifyListeners();
  }

  void remove(Product p) {
    final n = count(p);
    if (n == 0) return;
    if (n == 1) {
      _counts.remove(p.id);
    } else {
      _counts[p.id] = n - 1;
    }
    notifyListeners();
  }
}
