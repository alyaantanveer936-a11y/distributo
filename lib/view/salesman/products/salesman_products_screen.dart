import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_background.dart';
import '../../../../viewmodel/product_viewmodel.dart';

class SalesmanProductsScreen extends ConsumerWidget {
  const SalesmanProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productProvider);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("Products"),
        ),
        body: Padding(
          padding: const EdgeInsets.all(15.0),
          child: ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.inventory_2),
                  title: Text(product.name),
                  subtitle: Text(product.description),
                  trailing: Text("\$${product.price.toStringAsFixed(2)}"),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
