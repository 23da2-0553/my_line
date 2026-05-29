import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';

class DbSeeder {
  static Future<void> seedProducts() async {
    final service = FirestoreService();
    for (final product in sampleProducts) {
      await service.addProduct(product);
    }
    
    // Explicitly delete products removed from the catalog
    await FirebaseFirestore.instance.collection('products').doc('23').delete();
    await FirebaseFirestore.instance.collection('products').doc('32').delete();
    await FirebaseFirestore.instance.collection('products').doc('33').delete();
    await FirebaseFirestore.instance.collection('products').doc('34').delete();
    
    debugPrint('Products seeded and updated successfully');
  }
}
