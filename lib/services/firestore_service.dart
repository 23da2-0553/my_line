import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/product.dart';
import '../models/cart_item.dart';
import '../models/order_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- Users ---
  Future<void> createUserProfile(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUserProfile(String uid) async {
    DocumentSnapshot doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  Future<void> updateUserProfile(UserModel user) async {
    await _db.collection('users').doc(user.uid).set(user.toMap(), SetOptions(merge: true));
  }

  // --- Products ---
  Stream<List<Product>> getProducts() {
    return _db.collection('products').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Product.fromMap(doc.data(), int.tryParse(doc.id) ?? doc.data()['id'] ?? 0)).toList());
  }

  Future<void> addProduct(Product product) async {
    await _db.collection('products').doc(product.id.toString()).set(product.toMap());
  }

  // --- Cart ---
  Future<void> saveCart(String uid, List<CartItem> items) async {
    await _db.collection('cart').doc(uid).set({
      'items': items.map((item) => item.toMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<CartItem>> getCart(String uid) async {
    DocumentSnapshot doc = await _db.collection('cart').doc(uid).get();
    if (doc.exists && doc.data() != null) {
      final data = doc.data() as Map<String, dynamic>;
      final items = data['items'] as List<dynamic>?;
      return items?.map((e) => CartItem.fromMap(e)).toList() ?? [];
    }
    return [];
  }

  // --- Orders ---
  Future<void> placeOrder(OrderModel order) async {
    await _db.collection('orders').doc(order.id).set(order.toMap());
    // Save under user's subcollection
    await _db.collection('users').doc(order.userId).collection('orders').doc(order.id).set(order.toMap());
  }

  Stream<List<OrderModel>> getUserOrders(String uid) {
    return _db.collection('users').doc(uid).collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => OrderModel.fromMap(doc.data(), doc.id)).toList());
  }
}
