import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../model/category_model.dart';
import '../../model/product_model.dart';

class ProductSelectionCard extends StatelessWidget {
  final List<Category> categories;
  final Category? selectedCategory;
  final ValueChanged<Category?> onCategoryChanged;

  final List<Product> products;
  final Product? selectedProduct;
  final ValueChanged<Product?> onProductChanged;

  final int quantity;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;

  final VoidCallback onAddProduct;

  final VoidCallback onRequestNewCategory;
  final VoidCallback onRequestNewProduct;

  const ProductSelectionCard({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.products,
    required this.selectedProduct,
    required this.onProductChanged,
    required this.quantity,
    required this.onIncrease,
    required this.onDecrease,
    required this.onAddProduct,
    required this.onRequestNewCategory,
    required this.onRequestNewProduct,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.focusedBorder,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Product Selection",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 18),

          DropdownButtonFormField<Category>(
            value: selectedCategory,
            decoration: const InputDecoration(
              labelText: "Select Category",
            ),
            items: categories.map((category) {
              return DropdownMenuItem<Category>(
                value: category,
                child: Text(category.name),
              );
            }).toList(),
            onChanged: onCategoryChanged,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onRequestNewCategory,
              child: const Text("Request New Category"),
            ),
          ),

          const SizedBox(height: 16),

          DropdownButtonFormField<Product>(
            value: selectedProduct,
            decoration: const InputDecoration(
              labelText: "Select Product",
            ),
            items: products.map((product) {
              return DropdownMenuItem<Product>(
                value: product,
                child: Text(product.name),
              );
            }).toList(),
            onChanged: onProductChanged,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onRequestNewProduct,
              child: const Text("Request New Product"),
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            "Quantity",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              IconButton(
                onPressed: onDecrease,
                icon: const Icon(Icons.remove_circle_outline),
              ),

              Text(
                quantity.toString(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),

              IconButton(
                onPressed: onIncrease,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 45,
            child: ElevatedButton.icon(
              onPressed: onAddProduct,
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text("Add Product"),
            ),
          ),
        ],
      ),
    );
  }
}