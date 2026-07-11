import 'package:flutter_riverpod/legacy.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/distribution_model.dart';
import '../providers/auth_provider.dart';

class DistributionNotifier extends StateNotifier<List<Distribution>> {
  final String? adminId;
  DistributionNotifier(this.adminId) : super([]) {
    if (adminId != null) {
      _listenToDistributions();
    }
  }

  void _listenToDistributions() {
    FirebaseFirestore.instance.collection('distributions')
      .where('adminId', isEqualTo: adminId)
      .snapshots().listen((snapshot) {
      final distributions = snapshot.docs.map((doc) {
        return Distribution.fromJson(doc.data());
      }).toList();
      state = distributions;
    });
  }

  Future<void> addDistribution(Distribution distribution) async {
    await FirebaseFirestore.instance
        .collection('distributions')
        .doc(distribution.id)
        .set(distribution.toJson());
  }

  Future<void> updateDistribution(Distribution distribution) async {
    await FirebaseFirestore.instance
        .collection('distributions')
        .doc(distribution.id)
        .update(distribution.toJson());
  }

  Future<void> deleteDistribution(String id) async {
    await FirebaseFirestore.instance.collection('distributions').doc(id).delete();
  }
}

final distributionProvider = StateNotifierProvider<DistributionNotifier, List<Distribution>>((ref) {
  final adminId = ref.watch(currentAdminIdProvider);
  return DistributionNotifier(adminId);
});
