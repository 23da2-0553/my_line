// lib/providers/cart_provider.dart

import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../models/cart_item.dart';
import '../services/firestore_service.dart';

class CartProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  String? _userId;
  List<CartItem> _items = [];

  List<CartItem> get items => _items;

  int get itemCount => _items.length;

  double get total =>
      _items.fold(0, (sum, item) => sum + item.product.price * item.quantity);

  void setUserId(String? uid) {
    _userId = uid;
    if (uid != null) {
      _loadCartFromFirestore();
    } else {
      _items.clear();
      notifyListeners();
    }
  }

  Future<void> _loadCartFromFirestore() async {
    if (_userId != null) {
      try {
        _items = await _firestoreService.getCart(_userId!);
        debugPrint("Cart successfully loaded from Firestore for user $_userId: ${_items.length} items.");
        notifyListeners();
      } catch (e, stack) {
        debugPrint("Error loading cart from Firestore: $e");
        debugPrint(stack.toString());
      }
    }
  }

  Future<void> _saveCartToFirestore() async {
    if (_userId != null) {
      await _firestoreService.saveCart(_userId!, _items);
    }
  }

  void addItem(Product product, String size) {
    // Check if same product + size already in cart
    final existing = _items.firstWhere(
      (i) => i.product.id == product.id && i.size == size,
      orElse: () => CartItem(product: product, size: size, quantity: 0),
    );

    if (_items.contains(existing)) {
      existing.quantity++;
    } else {
      _items.add(CartItem(product: product, size: size));
    }
    _saveCartToFirestore();
    notifyListeners(); // tells Flutter to rebuild UI
  }

  void removeItem(int index) {
    _items.removeAt(index);
    _saveCartToFirestore();
    notifyListeners();
  }

  void updateQuantity(int index, int delta) {
    _items[index].quantity =
        (_items[index].quantity + delta).clamp(1, 99);
    _saveCartToFirestore();
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _saveCartToFirestore();
    notifyListeners();
  }
}