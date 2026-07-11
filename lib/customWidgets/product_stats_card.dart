import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class ProductStatsCard extends StatelessWidget {
  final int totalProducts;
  final int totalCategories;

  const ProductStatsCard({
    super.key,
    required this.totalProducts,
    required this.totalCategories,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.primary,
          width: 1.3,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _StatItem(
              icon: Icons.inventory_2_outlined,
              value: totalProducts.toString(),
              label: "Products",
            ),
          ),

          Container(
            height: 35,
            width: 1,
            color: AppColors.border,
          ),

          Expanded(
            child: _StatItem(
              icon: Icons.category_outlined,
              value: totalCategories.toString(),
              label: "Categories",
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          color: AppColors.primary,
          size: 20,
        ),

        const SizedBox(width: 8),

        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}