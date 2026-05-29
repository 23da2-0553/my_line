import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';
import '../utils/db_seeder.dart';

class ProductProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<Product> _products = [];
  bool _isLoading = true;
  bool _isSeeding = false;

  ProductProvider() {
    _firestoreService.getProducts().listen((products) async {
      _products = products;
      
      // Auto-seed if database is empty and we aren't already seeding
      if (_products.isEmpty && !_isSeeding) {
        _isSeeding = true;
        debugPrint("Firestore products collection is empty. Auto-seeding database...");
        try {
          await DbSeeder.seedProducts();
          debugPrint("Auto-seeding database completed successfully!");
        } catch (e) {
          debugPrint("Auto-seeding database failed: $e");
        } finally {
          _isSeeding = false;
        }
      } else {
        _isLoading = false;
        notifyListeners();
      }
    });
  }

  List<Product> get products => _products;
  bool get isLoading => _isLoading;

  List<Product> getProductsByCategory(String category) {
    if (category.toLowerCase() == 'all') {
      return _products;
    }
    return _products.where((p) => p.category.toLowerCase() == category.toLowerCase()).toList();
  }
}
