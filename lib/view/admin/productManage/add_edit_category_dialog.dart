

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../model/category_model.dart';
import '../../../viewmodel/category_viewmodel.dart';
import '../../../providers/auth_provider.dart';

void showAddEditCategoryDialog(BuildContext context, WidgetRef ref, {Category? category}) {
  final nameController = TextEditingController(text: category?.name ?? '');

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(category == null ? "Add Category" : "Edit Category"),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: "Category Name"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) return;
              
              if (category == null) {
                final adminId = ref.read(currentAdminIdProvider) ?? '';
                final newCategory = Category(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  adminId: adminId,
                  name: nameController.text.trim(),
                );
                ref.read(categoryProvider.notifier).addCategory(newCategory);
              } else {
                ref.read(categoryProvider.notifier).updateCategory(
                  category.copyWith(name: nameController.text.trim())
                );
              }
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      );
    },
  );
}
