import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../model/salesman_model.dart';


class SalesmanCard extends StatelessWidget {
  final Salesman salesman;

  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onAssignDistribution;
  final VoidCallback? onManagePermissions;
  final ValueChanged<bool>? onStatusChanged;

  const SalesmanCard({
    super.key,
    required this.salesman,
    this.onEdit,
    this.onDelete,
    this.onAssignDistribution,
    this.onManagePermissions,
    this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(
          color: AppColors.border,
        ),
      ),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
          child: const Icon(
            Icons.person,
            color: AppColors.primary,
          ),
        ),

        title: Text(
          salesman.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),

        subtitle: Text(
          salesman.isActive ? "Active" : "Inactive",
          style: TextStyle(
            color: salesman.isActive
                ? Colors.green
                : Colors.red,
          ),
        ),

        childrenPadding: const EdgeInsets.all(15),

        children: [

          Row(
            children: [
              const Icon(Icons.email_outlined,size:20),
              const SizedBox(width:10),
              Expanded(child: Text(salesman.email)),
            ],
          ),

          const SizedBox(height:12),

          Row(
            children: [
              const Icon(Icons.phone_outlined,size:20),
              const SizedBox(width:10),
              Text(salesman.phone),
            ],
          ),

          const SizedBox(height:12),

          Row(
            children: [
              const Icon(Icons.location_city,size:20),
              const SizedBox(width:10),
              Expanded(
                child: Text(
                  salesman.distributionId.isEmpty
                      ? "No Distribution Assigned"
                      : salesman.distributionId,
                ),
              ),
            ],
          ),

          const Divider(height:30),

          SwitchListTile(
            value: salesman.isActive,
            onChanged: onStatusChanged,
            title: const Text("Active"),
            activeColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
          ),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.edit),
            title: const Text("Edit Salesman"),
            onTap: onEdit,
          ),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.location_on_outlined),
            title: const Text("Assign Distribution"),
            onTap: onAssignDistribution,
          ),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.security_outlined),
            title: const Text("Manage Permissions"),
            onTap: onManagePermissions,
          ),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(
              Icons.delete_outline,
              color: Colors.red,
            ),
            title: const Text(
              "Delete Salesman",
              style: TextStyle(
                color: Colors.red,
              ),
            ),
            onTap: onDelete,
          ),
        ],
      ),
    );
  }
}