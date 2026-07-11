import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_background.dart';
import '../../../../viewmodel/order_viewmodel.dart';
import '../../../../viewmodel/shop_viewmodel.dart';
import '../../../../viewmodel/salesman_viewmodel.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(orderProvider);
    final shops = ref.watch(shopProvider);
    final salesmen = ref.watch(salesmanProvider);

    final totalRevenue = orders.fold(0.0, (sum, o) => sum + o.totalAmount);
    final activeSalesmen = salesmen.where((s) => s.isActive).length;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("Reports Dashboard"),
        ),
        body: GridView.count(
          padding: const EdgeInsets.all(15.0),
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            _buildStatCard("Total Revenue", "\$${totalRevenue.toStringAsFixed(2)}", Icons.attach_money, Colors.green),
            _buildStatCard("Total Orders", "${orders.length}", Icons.shopping_cart, Colors.blue),
            _buildStatCard("Total Shops", "${shops.length}", Icons.storefront, Colors.orange),
            _buildStatCard("Active Salesmen", "$activeSalesmen", Icons.people, Colors.purple),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}
