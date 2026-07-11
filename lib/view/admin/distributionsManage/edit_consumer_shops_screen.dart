import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_background.dart';
import '../../../core/theme/app_colors.dart';
import '../../../model/distribution_model.dart';
import '../../../viewmodel/shop_viewmodel.dart';
import '../shopManage/add_edit_shop_dialog.dart';

class EditConsumerShopsScreen extends ConsumerWidget {
  final Distribution distribution;

  const EditConsumerShopsScreen({super.key, required this.distribution});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allShops = ref.watch(shopProvider);

    final assigned = allShops.where((s) => s.distributionId == distribution.id).toList();

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text("Shops: ${distribution.city}"),
        ),
        body: _buildAssignedList(context, ref, assigned),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            showAddEditShopDialog(context, ref, prefilledDistributionId: distribution.id);
          },
          icon: const Icon(Icons.add),
          label: const Text("Add Shop"),
          backgroundColor: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildAssignedList(BuildContext context, WidgetRef ref, List assigned) {
    if (assigned.isEmpty) {
      return const Center(
        child: Text("No shops assigned to this distribution.", style: TextStyle(color: Colors.white70)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: assigned.length,
      itemBuilder: (context, index) {
        final shop = assigned[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.primary,
              child: Icon(Icons.store, color: Colors.white),
            ),
            title: Text(shop.shopName, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(shop.address),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: AppColors.secondary),
                  onPressed: () {
                    showAddEditShopDialog(context, ref, shop: shop);
                  },
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.remove_circle, size: 18),
                  label: const Text("Unassign"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    ref.read(shopProvider.notifier).updateShop(
                      shop.copyWith(distributionId: '')
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("${shop.shopName} unassigned.")),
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
