import 'package:distributo/core/theme/app_background.dart';
import 'package:distributo/customWidgets/action_card.dart';
import 'package:distributo/customWidgets/profile_card.dart';

import 'package:distributo/view/admin/productManage/products_screen.dart';
import 'package:distributo/view/admin/requests_screen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/theme/app_colors.dart';
import 'distributionsManage/distributions_screen.dart';
import 'salesManage/salesmen_screen.dart';
import 'orderManage/admin_orders_screen.dart';
import 'reports/reports_screen.dart';
import 'profile/admin_profile_screen.dart';
import 'settings/admin_settings_screen.dart';
import '../../../customWidgets/app_drawer.dart';
import '../salesman/notifications/notifications_screen.dart';

class AdminDashboard extends StatefulWidget {
  final Map<String, dynamic>? adminData;
  const AdminDashboard({super.key, this.adminData});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    final int columns = isLandscape ? 3 : 2;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("Admin Panel"),
          actions: [
            IconButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsScreen()));
              },
              icon: const Icon(Icons.notifications_outlined),
            ),
          ],
        ),
        drawer: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseAuth.instance.currentUser != null
              ? FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser!.uid).snapshots()
              : const Stream.empty(),
          builder: (context, snapshot) {
            final data = snapshot.data?.data() as Map<String, dynamic>? ?? widget.adminData;
            return AppDrawer(
              settingsScreen: const AdminSettingsScreen(),
              profileScreen: const AdminProfileScreen(),
              userName: data?['name'] ?? "Admin User",
              userRole: data?['role'] ?? "Administrator",
              profileImageUrl: data?['profileImageUrl'],
            );
          }
        ),
        body: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseAuth.instance.currentUser != null
              ? FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser!.uid).snapshots()
              : const Stream.empty(),
          builder: (context, snapshot) {
            final data = snapshot.data?.data() as Map<String, dynamic>? ?? widget.adminData;
            
            return SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  ProfileCard(
                    name: data?['name'] ?? "Admin User",
                    companyName: data?['companyName'] ?? "Company Inc.",
                    role: data?['role'] ?? "Administrator",
                    place: data?['place'] ?? "Headquarters",
                    profileImageUrl: data?['profileImageUrl'],
                  ),
              const SizedBox(height: 10),              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10,horizontal: 16),
                child: GridView.count(
                  crossAxisCount: columns,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: isLandscape ? 1.0 : 0.8,

                  children: [
                    ActionCard(
                      icon: Icons.person_add,
                      iconColor: AppColors.success,
                      backgroundColor: AppColors.salesmanCard,
                      title: "Distributions",
                      description: "Add, update distributions",
                      buttonText: "Manage",
                      buttonColor: AppColors.success,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DistributionsScreen(),
                          ),
                        );
                      },
                    ),

                    ActionCard(
                      icon: Icons.people,
                      iconColor: AppColors.primary,
                      backgroundColor: AppColors.distributorCard,
                      title: "Salesmen",
                      description: "View, edit salesmen",
                      buttonText: "Manage",
                      buttonColor: AppColors.primary,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SalesmenScreen(),
                          ),
                        );
                      },
                    ),

                    ActionCard(
                      icon: Icons.inventory_2,
                      iconColor: AppColors.warning,
                      backgroundColor: AppColors.productCard,
                      title: "Products",
                      description: "Add, edit catalog",
                      buttonText: "Manage",
                      buttonColor: AppColors.warning,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ProductsScreen(),
                          ),
                        );
                      },
                    ),

                    ActionCard(
                      icon: Icons.business_center,
                      iconColor: AppColors.secondary,
                      backgroundColor: AppColors.visitCard,
                      title: "Orders",
                      description: "Manage orders",
                      buttonText: "Manage",
                      buttonColor: AppColors.secondary,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AdminOrdersScreen(),
                          ),
                        );
                      },
                    ),



                    ActionCard(
                      icon: Icons.bar_chart,
                      iconColor: AppColors.success,
                      backgroundColor: AppColors.distributorCard,
                      title: "Reports",
                      description: "View reports",
                      buttonText: "View",
                      buttonColor: AppColors.success,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ReportsScreen(),
                          ),
                        );
                      },
                    ),

                    ActionCard(
                      icon: Icons.notification_important,
                      iconColor: AppColors.error,
                      backgroundColor: AppColors.error.withValues(alpha: 0.1),
                      title: "Requests",
                      description: "Approve categories/products",
                      buttonText: "Review",
                      buttonColor: AppColors.error,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RequestsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
              ),
            );
          }
        ),
      ),
    );
  }
}
