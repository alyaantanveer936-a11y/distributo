import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class OrderSummaryCard extends StatelessWidget {
  final int totalProducts;
  final int totalQuantity;
  final double totalAmount;

  const OrderSummaryCard({
    super.key,
    required this.totalProducts,
    required this.totalQuantity,
    required this.totalAmount,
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
            "Order Summary",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 18),

          _buildRow("Products", totalProducts.toString()),

          const SizedBox(height: 12),

          _buildRow("Quantity", totalQuantity.toString()),

          const Divider(height: 30),

          _buildRow(
            "Grand Total",
            "Rs. ${totalAmount.toStringAsFixed(2)}",
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String title, String value,{bool isBold=false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [

        Text(
          title,
          style: TextStyle(
            fontWeight:
            isBold ? FontWeight.bold : FontWeight.w500,
            color: Colors.black,
          ),
        ),

        Text(
          value,
          style: TextStyle(
            fontWeight:
            isBold ? FontWeight.bold : FontWeight.w600,
            color: isBold
                ? AppColors.primary
                : Colors.black,
          ),
        ),

      ],
    );
  }
}