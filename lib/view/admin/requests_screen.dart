import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_background.dart';
import '../../../core/theme/app_colors.dart';
import '../../../viewmodel/category_viewmodel.dart';
import '../../../viewmodel/product_viewmodel.dart';

class RequestsScreen extends ConsumerWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoryProvider);
    final products = ref.watch(productProvider);

    final pendingCategories = categories.where((c) => c.isPending).toList();
    final pendingProducts = products.where((p) => p.isPending).toList();

    return DefaultTabController(
      length: 2,
      child: AppBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text("Pending Requests"),
            bottom: const TabBar(
              tabs: [
                Tab(text: "Categories"),
                Tab(text: "Products"),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _buildCategoryRequests(context, ref, pendingCategories),
              _buildProductRequests(context, ref, pendingProducts),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryRequests(BuildContext context, WidgetRef ref, List pendingCategories) {
    if (pendingCategories.isEmpty) {
      return const Center(
        child: Text("No category requests pending.", style: TextStyle(color: Colors.white70)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pendingCategories.length,
      itemBuilder: (context, index) {
        final category = pendingCategories[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.primary,
              child: Icon(Icons.category, color: Colors.white),
            ),
            title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text("Requested by Salesman"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.check_circle, color: AppColors.success),
                  onPressed: () {
                    ref.read(categoryProvider.notifier).updateCategory(
                      category.copyWith(isPending: false)
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("${category.name} approved.")),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.cancel, color: AppColors.error),
                  onPressed: () {
                    ref.read(categoryProvider.notifier).deleteCategory(category.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("${category.name} rejected.")),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductRequests(BuildContext context, WidgetRef ref, List pendingProducts) {
    if (pendingProducts.isEmpty) {
      return const Center(
        child: Text("No product requests pending.", style: TextStyle(color: Colors.white70)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: pendingProducts.length,
      itemBuilder: (context, index) {
        final product = pendingProducts[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.warning,
              child: Icon(Icons.inventory_2, color: Colors.white),
            ),
            title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("Price: \$${product.price}\nRequested by Salesman"),
            isThreeLine: true,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.check_circle, color: AppColors.success),
                  onPressed: () {
                    ref.read(productProvider.notifier).updateProduct(
                      product.copyWith(isPending: false)
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("${product.name} approved.")),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.cancel, color: AppColors.error),
                  onPressed: () {
                    ref.read(productProvider.notifier).deleteProduct(product.id);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("${product.name} rejected.")),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
