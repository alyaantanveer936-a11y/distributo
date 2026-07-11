import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../model/visit_model.dart';
import '../providers/auth_provider.dart';

class VisitNotifier extends StateNotifier<List<Visit>> {
  final String? adminId;

  VisitNotifier(this.adminId) : super([]) {
    if (adminId != null) {
      _listenToVisits();
    }
  }

  void _listenToVisits() {
    FirebaseFirestore.instance
        .collection('visits')
        .where('adminId', isEqualTo: adminId)
        .snapshots()
        .listen((snapshot) {
      final visits = snapshot.docs.map((doc) {
        return Visit.fromJson(doc.data());
      }).toList();
      state = visits;
    });
  }

  Future<void> addVisit(Visit visit) async {
    state = [...state, visit];
    await FirebaseFirestore.instance.collection('visits').doc(visit.id).set(visit.toJson());
  }

  Future<void> updateVisit(Visit visit) async {
    state = [
      for (final v in state)
        if (v.id == visit.id) visit else v,
    ];
    await FirebaseFirestore.instance.collection('visits').doc(visit.id).update(visit.toJson());
  }

  Future<void> deleteVisit(String id) async {
    state = state.where((v) => v.id != id).toList();
    await FirebaseFirestore.instance.collection('visits').doc(id).delete();
  }
}

final visitProvider = StateNotifierProvider<VisitNotifier, List<Visit>>((ref) {
  final adminId = ref.watch(currentAdminIdProvider);
  return VisitNotifier(adminId);
});
