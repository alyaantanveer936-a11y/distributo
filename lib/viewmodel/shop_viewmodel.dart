import 'package:flutter_riverpod/legacy.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/shop_model.dart';
import '../providers/auth_provider.dart';

class ShopNotifier extends StateNotifier<List<Shop>> {
  final String? adminId;
  ShopNotifier(this.adminId) : super([]) {
    if (adminId != null) {
      _listenToShops();
    }
  }

  void _listenToShops() {
    FirebaseFirestore.instance.collection('shops')
      .where('adminId', isEqualTo: adminId)
      .snapshots().listen((snapshot) {
      final shops = snapshot.docs.map((doc) {
        return Shop.fromJson(doc.data());
      }).toList();
      state = shops;
    });
  }

  Future<void> addShop(Shop shop) async {
    await FirebaseFirestore.instance.collection('shops').doc(shop.id).set(shop.toJson());
  }

  Future<void> updateShop(Shop shop) async {
    await FirebaseFirestore.instance.collection('shops').doc(shop.id).update(shop.toJson());
  }

  Future<void> deleteShop(String id) async {
    await FirebaseFirestore.instance.collection('shops').doc(id).delete();
  }
}

final shopProvider = StateNotifierProvider<ShopNotifier, List<Shop>>((ref) {
  final adminId = ref.watch(currentAdminIdProvider);
  return ShopNotifier(adminId);
});
