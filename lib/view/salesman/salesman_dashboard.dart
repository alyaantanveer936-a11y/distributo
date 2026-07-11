import 'package:distributo/view/salesman/create_order_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_background.dart';
import '../../viewmodel/order_viewmodel.dart';
import '../../customWidgets/profile_card.dart';
import '../../customWidgets/salesmanReusableCards/dashboard_stats_card.dart';
import '../../viewmodel/distribution_viewmodel.dart';
import '../../model/distribution_model.dart';
import '../../customWidgets/salesmanReusableCards/reusable_action_card.dart';
import 'myOrders/my_orders_screen.dart';
import 'products/salesman_products_screen.dart';
import 'profile/salesman_profile_screen.dart';
import 'visitHistory/visit_history_screen.dart';
import 'notifications/notifications_screen.dart';
import 'settings/salesman_settings_screen.dart';
import '../../customWidgets/app_drawer.dart';

class SalesmanDashboard extends ConsumerStatefulWidget {
  final Map<String, dynamic>? salesmanData;
  const SalesmanDashboard({super.key, this.salesmanData});

  @override
  ConsumerState<SalesmanDashboard> createState() => _SalesmanDashboardState();
}

class _SalesmanDashboardState extends ConsumerState<SalesmanDashboard> {

  @override
  Widget build(BuildContext context) {
    final allOrders = ref.watch(orderProvider);
    final totalOrders = allOrders.length;
    final today = DateTime.now();
    final todaysOrders = allOrders.where((order) {
      return order.orderDate.year == today.year &&
             order.orderDate.month == today.month &&
             order.orderDate.day == today.day;
    }).length;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("Salesman panel"),
          actions: [
            IconButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsScreen()));
              },
              icon: const Icon(Icons.notifications_outlined),
            ),
          ],
        ),
        drawer: StreamBuilder<QuerySnapshot>(
          stream: FirebaseAuth.instance.currentUser != null && FirebaseAuth.instance.currentUser!.email != null
              ? FirebaseFirestore.instance.collection('salesmen').where('email', isEqualTo: FirebaseAuth.instance.currentUser!.email).snapshots()
              : const Stream.empty(),
          builder: (context, snapshot) {
            Map<String, dynamic>? data = widget.salesmanData;
            if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
              data = snapshot.data!.docs.first.data() as Map<String, dynamic>;
            }
            return AppDrawer(
              settingsScreen: const SalesmanSettingsScreen(),
              profileScreen: const SalesmanProfileScreen(),
              userName: data?['name'] ?? "Salesman User",
              userRole: "Salesman",
              profileImageUrl: data?['profileImage'],
            );
          }
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseAuth.instance.currentUser != null && FirebaseAuth.instance.currentUser!.email != null
              ? FirebaseFirestore.instance.collection('salesmen').where('email', isEqualTo: FirebaseAuth.instance.currentUser!.email).snapshots()
              : const Stream.empty(),
          builder: (context, snapshot) {
            Map<String, dynamic>? data = widget.salesmanData;
            if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
              data = snapshot.data!.docs.first.data() as Map<String, dynamic>;
            }
            return SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  FutureBuilder<DocumentSnapshot>(
                    future: data?['adminId'] != null ? FirebaseFirestore.instance.collection('users').doc(data!['adminId']).get() : null,
                    builder: (context, adminSnapshot) {
                      String companyName = "Company";
                      if (adminSnapshot.hasData && adminSnapshot.data!.exists) {
                        companyName = adminSnapshot.data!.get('companyName') ?? "Company";
                      }
                      
                      final distributions = ref.watch(distributionProvider);
                      final distributionId = data?['distributionId'];
                      final distributionName = distributions.firstWhere((d) => d.id == distributionId, orElse: () => const Distribution(id: '', city: 'Region', adminId: '')).city;

                      return ProfileCard(
                        name: data?['name'] ?? "Salesman User",
                        companyName: companyName,
                        role: "Salesman",
                        place: distributionName,
                        profileImageUrl: data?['profileImage'],
                      );
                    }
                  ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 10),
                child: Column(
                  children: [
                    DashboardStatsCard(
                      leftTitle: "Total Orders",
                      leftValue: totalOrders.toString(),
                      rightTitle: "Today's Orders",
                      rightValue: todaysOrders.toString(),
                    ),
                    const SizedBox(height: 20),
                    DashboardActionCard(
                      icon: Icons.shopping_cart_outlined,
                      title: "Create Order",
                      subtitle: "Create a new customer order",
                      onTap: () {Navigator.push(context, MaterialPageRoute(builder: (context)=>const CreateOrderScreen()));},
                    ),
                    DashboardActionCard(
                      icon: Icons.receipt_long_outlined,
                      title: "My Orders",
                      subtitle: "View all your orders",
                      onTap: () {Navigator.push(context, MaterialPageRoute(builder: (context)=>const MyOrdersScreen()));},
                    ),
                    DashboardActionCard(
                      icon: Icons.inventory_2_outlined,
                      title: "Products",
                      subtitle: "Browse available products",
                      onTap: () {Navigator.push(context, MaterialPageRoute(builder: (context)=>const SalesmanProductsScreen()));},
                    ),
                    DashboardActionCard(
                      icon: Icons.location_on_outlined,
                      title: "Visit History",
                      subtitle: "View shop visits",
                      onTap: () {Navigator.push(context, MaterialPageRoute(builder: (context)=>const VisitHistoryScreen()));},
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
      ));
    }
}
