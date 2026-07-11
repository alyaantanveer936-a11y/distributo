import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../model/distribution_model.dart';
import '../../../viewmodel/distribution_viewmodel.dart';
import 'add_edit_distribution_dialog.dart';
import 'distribution_details_screen.dart';
import 'edit_assigned_salesmen_screen.dart';
import 'edit_consumer_shops_screen.dart';
import '../shopManage/add_edit_shop_dialog.dart';
import '../../../core/theme/app_colors.dart';

class DropDownCard extends ConsumerWidget {
  final Distribution distribution;

  const DropDownCard({
    super.key,
    required this.distribution,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: ExpansionTile(
        leading: const Icon(Icons.location_city),
        title: Text(distribution.city),
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              child: const Icon(Icons.visibility, color: AppColors.primary),
            ),
            title: const Text("View Details"),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DistributionDetailsScreen(distribution: distribution),
                ),
              );
            },
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.secondary.withValues(alpha: 0.15),
              child: const Icon(Icons.edit, color: AppColors.secondary),
            ),
            title: const Text("Edit Distribution"),
            onTap: () {
              showAddEditDistributionDialog(context, ref, distribution: distribution);
            },
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.salesmanCard.withValues(alpha: 0.2),
              child: const Icon(Icons.people, color: AppColors.salesmanCard),
            ),
            title: const Text('Edit Assigned Salesmen'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditAssignedSalesmenScreen(distribution: distribution),
                ),
              );
            },
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.productCard.withValues(alpha: 0.2),
              child: const Icon(Icons.storefront, color: AppColors.productCard),
            ),
            title: const Text('Edit Consumer Shops'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EditConsumerShopsScreen(distribution: distribution),
                ),
              );
            },
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.success.withValues(alpha: 0.15),
              child: const Icon(Icons.add_business, color: AppColors.success),
            ),
            title: const Text('Add Shop to Distribution'),
            onTap: () {
              showAddEditShopDialog(context, ref, prefilledDistributionId: distribution.id);
            },
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.error.withValues(alpha: 0.15),
              child: const Icon(Icons.delete, color: AppColors.error),
            ),
            title: const Text('Delete Distribution'),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Confirm Delete"),
                  content: Text("Are you sure you want to delete ${distribution.city}?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Cancel"),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
                      onPressed: () {
                        ref.read(distributionProvider.notifier).deleteDistribution(distribution.id);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("${distribution.city} deleted")),
                        );
                      },
                      child: const Text("Delete"),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}