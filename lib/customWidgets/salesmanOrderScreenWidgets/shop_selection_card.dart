import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../model/shop_model.dart';

class ShopSelectionCard extends StatelessWidget {
  final List<Shop> shops;
  final Shop? selectedShop;

  final ValueChanged<Shop?> onShopChanged;
  final VoidCallback onRequestNewShop;

  const ShopSelectionCard({
    super.key,
    required this.shops,
    required this.selectedShop,
    required this.onShopChanged,
    required this.onRequestNewShop,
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
            "Shop Information",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 18),

          DropdownButtonFormField<Shop>(
            value: selectedShop,
            decoration: const InputDecoration(
              labelText: "Select Shop",
            ),
            items: shops.map((shop) {
              return DropdownMenuItem(
                value: shop,
                child: Text(shop.shopName),
              );
            }).toList(),
            onChanged: onShopChanged,
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onRequestNewShop,
              icon: const Icon(Icons.add_business),
              label: const Text("Request New Shop"),
            ),
          ),
        ],
      ),
    );
  }
}