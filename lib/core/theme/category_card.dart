import 'package:flutter/material.dart';

import '../../model/product_model.dart';
import '../../model/category_model.dart';
import 'app_colors.dart';

class CategoryCard extends StatelessWidget {
  final Category category;
  final List<Product> products;

  final bool showProductActions;
  final bool showAddProductButton;

  final VoidCallback? onAddProduct;
  final Function(Product)? onEditProduct;
  final Function(Product)? onDeleteProduct;
  final Function(Product)? onApproveProduct;
  final Function(Product)? onRejectProduct;

  const CategoryCard({
    super.key,
    required this.category,
    required this.products,
    this.showProductActions = false,
    this.showAddProductButton = false,
    this.onAddProduct,
    this.onEditProduct,
    this.onDeleteProduct,
    this.onApproveProduct,
    this.onRejectProduct,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
      child: ExpansionTile(
        leading: const Icon(Icons.category_outlined, color: AppColors.primary),
        title: Text(
          category.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text("${products.length} Products"),

        children: [
          ...products.map(
            (product) => ListTile(
              leading: const Icon(Icons.inventory_2_outlined),

              title: Row(
                children: [
                  Expanded(child: Text(product.name)),
                  if (product.isPending)
                    const Padding(
                      padding: EdgeInsets.only(left: 8.0),
                      child: Chip(
                        label: Text("Pending", style: TextStyle(fontSize: 10)),
                        padding: EdgeInsets.zero,
                      ),
                    ),
                ],
              ),

              subtitle: Text("Rs. ${product.price}"),

              trailing:
                  showProductActions
                      ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (product.isPending) ...[
                            IconButton(
                              icon: const Icon(Icons.check_circle, color: Colors.green),
                              onPressed: () => onApproveProduct?.call(product),
                            ),
                            IconButton(
                              icon: const Icon(Icons.cancel, color: Colors.red),
                              onPressed: () => onRejectProduct?.call(product),
                            ),
                          ] else ...[
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: AppColors.primary,
                              ),
                              onPressed: () => onEditProduct?.call(product),
                            ),

                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.error,
                              ),
                              onPressed: () => onDeleteProduct?.call(product),
                            ),
                          ],
                        ],
                      )
                      : null,
            ),
          ),

          if (showAddProductButton)
            Padding(
              padding: const EdgeInsets.all(12),
              child: OutlinedButton.icon(
                onPressed: onAddProduct,
                icon: const Icon(Icons.add),
                label: const Text("Add Product"),
              ),
            ),
        ],
      ),
    );
  }
}
