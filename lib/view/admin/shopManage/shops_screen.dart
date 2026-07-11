import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_background.dart';
import '../../../../viewmodel/shop_viewmodel.dart';
import 'add_edit_shop_dialog.dart';

class ShopsScreen extends ConsumerWidget {
  const ShopsScreen({super.key});

  Widget _buildShopList(BuildContext context, WidgetRef ref, List shops, bool isPending) {
    if (shops.isEmpty) {
      return Center(child: Text(isPending ? "No pending shops." : "No approved shops."));
    }
    return ListView.builder(
      itemCount: shops.length,
      itemBuilder: (context, index) {
        final shop = shops[index];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.store),
            title: Text(shop.shopName),
            subtitle: Text(shop.ownerName),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isPending) ...[
                  IconButton(
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    tooltip: "Approve",
                    onPressed: () {
                      ref.read(shopProvider.notifier).updateShop(shop.copyWith(isPending: false));
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.red),
                    tooltip: "Reject",
                    onPressed: () {
                      ref.read(shopProvider.notifier).deleteShop(shop.id);
                    },
                  ),
                ] else ...[
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () {
                      showAddEditShopDialog(context, ref, shop: shop);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      ref.read(shopProvider.notifier).deleteShop(shop.id);
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allShops = ref.watch(shopProvider);
    final approvedShops = allShops.where((s) => !s.isPending).toList();
    final pendingShops = allShops.where((s) => s.isPending).toList();

    return DefaultTabController(
      length: 2,
      child: AppBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text("Manage Shops"),
            bottom: const TabBar(
              tabs: [
                Tab(text: "Approved"),
                Tab(text: "Pending"),
              ],
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      showAddEditShopDialog(context, ref);
                    },
                    icon: const Icon(Icons.storefront),
                    label: const Text(
                      "Add Shop",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildShopList(context, ref, approvedShops, false),
                      _buildShopList(context, ref, pendingShops, true),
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
