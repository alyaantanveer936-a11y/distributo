import 'package:flutter_riverpod/legacy.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import '../model/order_model.dart';
import '../providers/auth_provider.dart';

class OrderNotifier extends StateNotifier<List<Order>> {
  final String? adminId;
  OrderNotifier(this.adminId) : super([]) {
    if (adminId != null) {
      _listenToOrders();
    }
  }

  void _listenToOrders() {
    FirebaseFirestore.instance.collection('orders')
      .where('adminId', isEqualTo: adminId)
      .snapshots().listen((snapshot) {
      final orders = snapshot.docs.map((doc) {
        return Order.fromJson(doc.data());
      }).toList();
      state = orders;
    });
  }

  Future<void> addOrder(Order order) async {
    await FirebaseFirestore.instance.collection('orders').doc(order.id).set(order.toJson());
  }

  Future<void> updateOrder(Order order) async {
    await FirebaseFirestore.instance.collection('orders').doc(order.id).update(order.toJson());
  }

  Future<void> deleteOrder(String id) async {
    await FirebaseFirestore.instance.collection('orders').doc(id).delete();
  }
}

final orderProvider = StateNotifierProvider<OrderNotifier, List<Order>>((ref) {
  final adminId = ref.watch(currentAdminIdProvider);
  return OrderNotifier(adminId);
});
