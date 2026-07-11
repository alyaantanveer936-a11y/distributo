import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_background.dart';
import '../../../model/distribution_model.dart';
import '../../../viewmodel/salesman_viewmodel.dart';
import '../../../viewmodel/shop_viewmodel.dart';

class DistributionDetailsScreen extends ConsumerWidget {
  final Distribution distribution;

  const DistributionDetailsScreen({super.key, required this.distribution});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allSalesmen = ref.watch(salesmanProvider);
    final allShops = ref.watch(shopProvider);

    final assignedSalesmen = allSalesmen.where((s) => s.distributionId == distribution.id).toList();
    final assignedShops = allShops.where((s) => s.distributionId == distribution.id).toList();

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: Text("${distribution.city} Details")),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Total Assigned Salesmen", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(assignedSalesmen.length.toString(), style: const TextStyle(fontSize: 16)),
                        ],
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Total Consumer Shops", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(assignedShops.length.toString(), style: const TextStyle(fontSize: 16)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text("Assigned Salesmen", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              if (assignedSalesmen.isEmpty)
                const Text("No salesmen assigned.", style: TextStyle(color: Colors.white70))
              else
                ...assignedSalesmen.map((s) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.person),
                    title: Text(s.name),
                    subtitle: Text(s.phone),
                  ),
                )),
              const SizedBox(height: 20),
              const Text("Assigned Shops", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              if (assignedShops.isEmpty)
                const Text("No shops assigned.", style: TextStyle(color: Colors.white70))
              else
                ...assignedShops.map((shop) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.store),
                    title: Text(shop.shopName),
                    subtitle: Text(shop.address),
                  ),
                )),
            ],
          ),
        ),
      ),
    );
  }
}
