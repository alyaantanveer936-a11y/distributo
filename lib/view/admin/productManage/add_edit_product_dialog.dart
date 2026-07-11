import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../model/product_model.dart';
import '../../../../viewmodel/product_viewmodel.dart';
import '../../../../providers/auth_provider.dart';

void showAddEditProductDialog(BuildContext context, WidgetRef ref, String categoryId, {Product? product}) {
  final nameController = TextEditingController(text: product?.name ?? '');
  final descController = TextEditingController(text: product?.description ?? '');
  final priceController = TextEditingController(text: product?.price.toString() ?? '');

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(product == null ? "Add Product" : "Edit Product"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Product Name"),
              ),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: "Description"),
              ),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: "Price"),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty || priceController.text.trim().isEmpty) return;
              
              final price = double.tryParse(priceController.text.trim()) ?? 0.0;
              
              if (product == null) {
                final adminId = ref.read(currentAdminIdProvider) ?? '';
                final newProduct = Product(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  adminId: adminId,
                  categoryId: categoryId,
                  name: nameController.text.trim(),
                  description: descController.text.trim(),
                  price: price,
                );
                ref.read(productProvider.notifier).addProduct(newProduct);
              } else {
                ref.read(productProvider.notifier).updateProduct(
                  product.copyWith(
                    name: nameController.text.trim(),
                    description: descController.text.trim(),
                    price: price,
                  )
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
