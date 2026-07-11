import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_background.dart';
import '../../../core/theme/category_card.dart';
import '../../../customWidgets/product_stats_card.dart';
import '../../../viewmodel/category_viewmodel.dart';
import '../../../viewmodel/product_viewmodel.dart';
import 'add_edit_category_dialog.dart';
import 'add_edit_product_dialog.dart';
import '../../../model/category_model.dart';
import '../../../model/product_model.dart';

class ProductsScreen extends ConsumerWidget {
  const ProductsScreen({super.key});

  Widget _buildCategoryList(BuildContext context, WidgetRef ref, List<Category> categories, List<Product> products, bool isPending) {
    if (categories.isEmpty) {
      return Center(child: Text(isPending ? "No pending categories." : "No approved categories."));
    }
    return ListView.builder(
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final categoryProducts = products.where((product) => product.categoryId == category.id).toList();

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: isPending 
          ? Card(
              child: ListTile(
                title: Text(category.name),
                subtitle: const Text("Pending Approval"),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.check_circle, color: Colors.green),
                      tooltip: "Approve",
                      onPressed: () {
                        ref.read(categoryProvider.notifier).updateCategory(category.copyWith(isPending: false));
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.cancel, color: Colors.red),
                      tooltip: "Reject",
                      onPressed: () {
                        ref.read(categoryProvider.notifier).deleteCategory(category.id);
                      },
                    ),
                  ],
                ),
              ),
            )
          : CategoryCard(
              category: category,
              products: categoryProducts,
              showProductActions: true,
              showAddProductButton: true,
              onAddProduct: () {
                showAddEditProductDialog(context, ref, category.id);
              },
              onEditProduct: (product) {
                showAddEditProductDialog(context, ref, category.id, product: product);
              },
              onDeleteProduct: (product) {
                ref.read(productProvider.notifier).deleteProduct(product.id);
              },
              onApproveProduct: (product) {
                ref.read(productProvider.notifier).updateProduct(product.copyWith(isPending: false));
              },
              onRejectProduct: (product) {
                ref.read(productProvider.notifier).deleteProduct(product.id);
              },
            ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allCategories = ref.watch(categoryProvider);
    final products = ref.watch(productProvider);

    final approvedCategories = allCategories.where((c) => !c.isPending).toList();
    final pendingCategories = allCategories.where((c) => c.isPending).toList();

    return DefaultTabController(
      length: 2,
      child: AppBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text("Manage Products"),
            bottom: const TabBar(
              tabs: [
                Tab(text: "Approved"),
                Tab(text: "Pending"),
              ],
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      showAddEditCategoryDialog(context, ref);
                    },
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text(
                      "Add Category",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                ProductStatsCard(
                  totalProducts: products.length,
                  totalCategories: allCategories.length,
                ),

                const SizedBox(height: 15),

                Expanded(
                  child: TabBarView(
                    children: [
                      _buildCategoryList(context, ref, approvedCategories, products, false),
                      _buildCategoryList(context, ref, pendingCategories, products, true),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}