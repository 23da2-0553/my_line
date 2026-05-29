import 'package:flutter/foundation.dart';
import '../models/product.dart';

class RecentlyViewedProvider extends ChangeNotifier {
  final List<Product> _items = [];
  static const int _maxItems = 8;

  List<Product> get items => List.unmodifiable(_items);

  void addProduct(Product product) {
    // Remove if already exists (to move it to front)
    _items.removeWhere((p) => p.id == product.id);
    // Insert at the beginning
    _items.insert(0, product);
    // Keep only the last _maxItems
    if (_items.length > _maxItems) {
      _items.removeRange(_maxItems, _items.length);
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
