import 'package:flutter_riverpod/legacy.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/product_model.dart';
import '../providers/auth_provider.dart';

class ProductNotifier extends StateNotifier<List<Product>> {
  final String? adminId;
  ProductNotifier(this.adminId) : super([]) {
    if (adminId != null) {
      _listenToProducts();
    }
  }

  void _listenToProducts() {
    FirebaseFirestore.instance.collection('products')
      .where('adminId', isEqualTo: adminId)
      .snapshots().listen((snapshot) {
      final products = snapshot.docs.map((doc) {
        return Product.fromJson(doc.data());
      }).toList();
      state = products;
    });
  }

  Future<void> addProduct(Product product) async {
    await FirebaseFirestore.instance.collection('products').doc(product.id).set(product.toJson());
  }

  Future<void> updateProduct(Product product) async {
    await FirebaseFirestore.instance.collection('products').doc(product.id).update(product.toJson());
  }

  Future<void> deleteProduct(String id) async {
    await FirebaseFirestore.instance.collection('products').doc(id).delete();
  }
}

final productProvider = StateNotifierProvider<ProductNotifier, List<Product>>((ref) {
  final adminId = ref.watch(currentAdminIdProvider);
  return ProductNotifier(adminId);
});
