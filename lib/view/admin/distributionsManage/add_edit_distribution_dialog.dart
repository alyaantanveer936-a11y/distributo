import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../model/distribution_model.dart';
import '../../../../viewmodel/distribution_viewmodel.dart';
import '../../../../providers/auth_provider.dart';

void showAddEditDistributionDialog(BuildContext context, WidgetRef ref, {Distribution? distribution}) {
  final cityController = TextEditingController(text: distribution?.city ?? '');

  showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(distribution == null ? "Add Distribution" : "Edit Distribution"),
        content: TextField(
          controller: cityController,
          decoration: const InputDecoration(labelText: "City Name"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (cityController.text.trim().isEmpty) return;
              
              if (distribution == null) {
                final adminId = ref.read(currentAdminIdProvider) ?? '';
                final newDistribution = Distribution(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  adminId: adminId,
                  city: cityController.text.trim(),
                );
                ref.read(distributionProvider.notifier).addDistribution(newDistribution);
              } else {
                ref.read(distributionProvider.notifier).updateDistribution(
                  distribution.copyWith(city: cityController.text.trim())
                );
              }
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      );
    },
  );
}
