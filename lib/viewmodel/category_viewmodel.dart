import 'package:flutter_riverpod/legacy.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/category_model.dart';
import '../providers/auth_provider.dart';

class CategoryNotifier extends StateNotifier<List<Category>> {
  final String? adminId;
  CategoryNotifier(this.adminId) : super([]) {
    if (adminId != null) {
      _listenToCategories();
    }
  }

  void _listenToCategories() {
    FirebaseFirestore.instance.collection('categories')
      .where('adminId', isEqualTo: adminId)
      .snapshots().listen((snapshot) {
      final categories = snapshot.docs.map((doc) {
        return Category.fromJson(doc.data());
      }).toList();
      state = categories;
    });
  }

  Future<void> addCategory(Category category) async {
    await FirebaseFirestore.instance.collection('categories').doc(category.id).set(category.toJson());
  }

  Future<void> updateCategory(Category category) async {
    await FirebaseFirestore.instance.collection('categories').doc(category.id).update(category.toJson());
  }

  Future<void> deleteCategory(String id) async {
    await FirebaseFirestore.instance.collection('categories').doc(id).delete();
  }
}

final categoryProvider = StateNotifierProvider<CategoryNotifier, List<Category>>((ref) {
  final adminId = ref.watch(currentAdminIdProvider);
  return CategoryNotifier(adminId);
});
