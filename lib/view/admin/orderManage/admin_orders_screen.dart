import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_background.dart';
import '../../../../viewmodel/order_viewmodel.dart';
import '../../../../viewmodel/shop_viewmodel.dart';
import '../../../../viewmodel/salesman_viewmodel.dart';
import '../../../../model/order_model.dart';
import '../../../../model/shop_model.dart';
import '../../../../model/salesman_model.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';

class AdminOrdersScreen extends ConsumerWidget {
  const AdminOrdersScreen({super.key});

  void _showOrderDetails(BuildContext context, WidgetRef ref, Order order) {
    final shops = ref.read(shopProvider);
    final salesmen = ref.read(salesmanProvider);
    
    final shop = shops.firstWhere((s) => s.id == order.shopId, orElse: () => Shop(
      id: '', 
      adminId: '',
      shopName: 'Unknown Shop', 
      ownerName: '', 
      phone: '', 
      address: '', 
      distributionId: '', 
      latitude: 0.0, 
      longitude: 0.0
    ));
    final salesman = salesmen.firstWhere((s) => s.id == order.salesmanId, orElse: () => Salesman(id: '', adminId: '', name: 'Unknown Salesman', email: '', phone: '', isActive: true, password: '', distributionId: ''));

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Order #${order.id}"),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Salesman: ${salesman.name}", style: const TextStyle(fontWeight: FontWeight.bold)),
                Text("Shop: ${shop.shopName}", style: const TextStyle(fontWeight: FontWeight.bold)),
                const Divider(),
                Text("Date: ${DateFormat('dd MMM yyyy, hh:mm a').format(order.orderDate)}"),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text("Status: "),
                    DropdownButton<String>(
                      value: ['Pending', 'Approved', 'Completed', 'Rejected'].contains(order.status) ? order.status : 'Pending',
                      items: ['Pending', 'Approved', 'Completed', 'Rejected'].map((status) {
                        return DropdownMenuItem(value: status, child: Text(status));
                      }).toList(),
                      onChanged: (newStatus) {
                        if (newStatus != null) {
                          ref.read(orderProvider.notifier).updateOrder(order.copyWith(status: newStatus));
                          Navigator.pop(context);
                        }
                      },
                    ),
                  ],
                ),
                Text("Total: \$${order.totalAmount.toStringAsFixed(2)}"),
                const Divider(),
                if (order.latitude != null && order.longitude != null) ...[
                  const Text("Location:", style: TextStyle(fontWeight: FontWeight.bold)),
                  InkWell(
                    onTap: () async {
                      final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=${order.latitude},${order.longitude}');
                      if (await canLaunchUrl(url)) {
                        await launchUrl(url, mode: LaunchMode.externalApplication);
                      }
                    },
                    child: Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.blue),
                        const SizedBox(width: 5),
                        Text(
                          "Lat: ${order.latitude!.toStringAsFixed(4)}, Lng: ${order.longitude!.toStringAsFixed(4)}",
                          style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (order.shopImageUrl != null && order.shopImageUrl!.isNotEmpty) ...[
                  const Text("Shop Image:", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  order.shopImageUrl!.startsWith('http')
                      ? Image.network(order.shopImageUrl!, height: 150, width: double.infinity, fit: BoxFit.cover)
                      : Image.memory(base64Decode(order.shopImageUrl!), height: 150, width: double.infinity, fit: BoxFit.cover),
                  const SizedBox(height: 10),
                ],
                const Divider(),
                const Text("Items:", style: TextStyle(fontWeight: FontWeight.bold)),
                ...order.items.map((item) => Text("${item.quantity}x ${item.productName} - \$${item.total.toStringAsFixed(2)}")),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Close"),
            ),
          ],
        );
      },
    );
  }

  Widget _buildOrderList(List<Order> orders, BuildContext context, WidgetRef ref) {
    if (orders.isEmpty) {
      return const Center(child: Text("No orders available."));
    }
    return ListView.builder(
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return Card(
          elevation: 3,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _showOrderDetails(context, ref, order),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListTile(
                title: Text("Order #${order.id}", style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                  "Status: ${order.status}\nDate: ${DateFormat('dd MMM yyyy').format(order.orderDate)}\nTotal: \$${order.totalAmount.toStringAsFixed(2)}"
                ),
                trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                isThreeLine: true,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allOrders = ref.watch(orderProvider);
    
    final pendingOrders = allOrders.where((o) => o.status == 'Pending').toList();
    final approvedOrders = allOrders.where((o) => o.status == 'Approved').toList();
    final completedOrders = allOrders.where((o) => o.status == 'Completed').toList();
    final rejectedOrders = allOrders.where((o) => o.status == 'Rejected').toList();

    return DefaultTabController(
      length: 4,
      child: AppBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: const Text("Manage Orders"),
            bottom: const TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: "Pending"),
                Tab(text: "Approved"),
                Tab(text: "Completed"),
                Tab(text: "Rejected"),
              ],
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(15.0),
            child: TabBarView(
              children: [
                _buildOrderList(pendingOrders, context, ref),
                _buildOrderList(approvedOrders, context, ref),
                _buildOrderList(completedOrders, context, ref),
                _buildOrderList(rejectedOrders, context, ref),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
