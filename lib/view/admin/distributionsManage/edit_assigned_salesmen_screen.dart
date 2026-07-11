import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_background.dart';
import '../../../core/theme/app_colors.dart';
import '../../../model/distribution_model.dart';
import '../../../viewmodel/salesman_viewmodel.dart';


class EditAssignedSalesmenScreen extends ConsumerWidget {
  final Distribution distribution;

  const EditAssignedSalesmenScreen({super.key, required this.distribution});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allSalesmen = ref.watch(salesmanProvider);

    final assigned = allSalesmen.where((s) => s.distributionId == distribution.id).toList();
    final unassigned = allSalesmen.where((s) => s.distributionId != distribution.id).toList();

    return DefaultTabController(
      length: 2,
      child: AppBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text("Salesmen: ${distribution.city}"),
            bottom: const TabBar(
              tabs: [
                Tab(text: "Assigned"),
                Tab(text: "Other Salesmen"),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _buildAssignedList(context, ref, assigned),
              _buildUnassignedList(context, ref, unassigned),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAssignedList(BuildContext context, WidgetRef ref, List assigned) {
    if (assigned.isEmpty) {
      return const Center(
        child: Text("No salesmen assigned to this distribution.", style: TextStyle(color: Colors.white70)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: assigned.length,
      itemBuilder: (context, index) {
        final salesman = assigned[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.primary,
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text(salesman.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(salesman.phone),
            trailing: TextButton.icon(
              icon: const Icon(Icons.remove_circle, size: 18),
              label: const Text("Unassign"),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.error,
              ),
              onPressed: () {
                ref.read(salesmanProvider.notifier).updateSalesman(
                  salesman.copyWith(distributionId: '')
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("${salesman.name} unassigned.")),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildUnassignedList(BuildContext context, WidgetRef ref, List unassigned) {
    if (unassigned.isEmpty) {
      return const Center(
        child: Text("All salesmen are already assigned here.", style: TextStyle(color: Colors.white70)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: unassigned.length,
      itemBuilder: (context, index) {
        final salesman = unassigned[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.grey,
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: Text(salesman.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(salesman.distributionId.isEmpty ? "Unassigned" : "Assigned elsewhere"),
            trailing: TextButton.icon(
              icon: const Icon(Icons.add_circle, size: 18),
              label: const Text("Assign"),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.success,
              ),
              onPressed: () {
                ref.read(salesmanProvider.notifier).updateSalesman(
                  salesman.copyWith(distributionId: distribution.id)
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("${salesman.name} assigned.")),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
