import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../model/shop_model.dart';
import '../../../../viewmodel/shop_viewmodel.dart';
import '../../../../providers/auth_provider.dart';

void showAddEditShopDialog(BuildContext context, WidgetRef ref, {Shop? shop, String? prefilledDistributionId, bool isPending = false}) {
  final nameController = TextEditingController(text: shop?.shopName ?? '');
  final ownerController = TextEditingController(text: shop?.ownerName ?? '');
  final addressController = TextEditingController(text: shop?.address ?? '');
  final phoneController = TextEditingController(text: shop?.phone ?? '');
  final distributionIdController = TextEditingController(text: shop?.distributionId ?? prefilledDistributionId ?? '');
  final latController = TextEditingController(text: shop?.latitude.toString() ?? '0.0');
  final lngController = TextEditingController(text: shop?.longitude.toString() ?? '0.0');

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(shop == null ? "Add Shop" : "Edit Shop"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: "Shop Name")),
              TextField(controller: ownerController, decoration: const InputDecoration(labelText: "Owner Name")),
              TextField(controller: addressController, decoration: const InputDecoration(labelText: "Address")),
              TextField(controller: phoneController, decoration: const InputDecoration(labelText: "Phone")),
              TextField(controller: distributionIdController, decoration: const InputDecoration(labelText: "Distribution ID")),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) return;
              
              if (shop == null) {
                final adminId = ref.read(currentAdminIdProvider) ?? '';
                final newShop = Shop(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  adminId: adminId,
                  shopName: nameController.text.trim(),
                  ownerName: ownerController.text.trim(),
                  phone: phoneController.text.trim(),
                  address: addressController.text.trim(),
                  distributionId: distributionIdController.text.trim(),
                  latitude: double.tryParse(latController.text.trim()) ?? 0.0,
                  longitude: double.tryParse(lngController.text.trim()) ?? 0.0,
                  isPending: isPending,
                );
                ref.read(shopProvider.notifier).addShop(newShop);
              } else {
                ref.read(shopProvider.notifier).updateShop(
                  shop.copyWith(
                    shopName: nameController.text.trim(),
                    ownerName: ownerController.text.trim(),
                    phone: phoneController.text.trim(),
                    address: addressController.text.trim(),
                    distributionId: distributionIdController.text.trim(),
                    latitude: double.tryParse(latController.text.trim()) ?? 0.0,
                    longitude: double.tryParse(lngController.text.trim()) ?? 0.0,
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
