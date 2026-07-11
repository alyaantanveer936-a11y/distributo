import 'package:flutter_riverpod/legacy.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/salesman_model.dart';
import '../providers/auth_provider.dart';

class SalesmanNotifier extends StateNotifier<List<Salesman>> {
  final String? adminId;
  SalesmanNotifier(this.adminId) : super([]) {
    if (adminId != null) {
      _listenToSalesmen();
    }
  }

  void _listenToSalesmen() {
    FirebaseFirestore.instance.collection('salesmen')
      .where('adminId', isEqualTo: adminId)
      .snapshots().listen((snapshot) {
      final salesmen = snapshot.docs.map((doc) {
        return Salesman.fromJson(doc.data());
      }).toList();
      state = salesmen;
    });
  }

  Future<void> addSalesman(Salesman salesman) async {
    await FirebaseFirestore.instance.collection('salesmen').doc(salesman.id).set(salesman.toJson());
  }

  Future<void> updateSalesman(Salesman salesman) async {
    await FirebaseFirestore.instance.collection('salesmen').doc(salesman.id).update(salesman.toJson());
  }

  Future<void> deleteSalesman(String id) async {
    await FirebaseFirestore.instance.collection('salesmen').doc(id).delete();
  }
}

final salesmanProvider = StateNotifierProvider<SalesmanNotifier, List<Salesman>>((ref) {
  final adminId = ref.watch(currentAdminIdProvider);
  return SalesmanNotifier(adminId);
});
