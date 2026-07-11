import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_background.dart';
import '../../../../viewmodel/salesman_viewmodel.dart';
import 'salesman_managing_screen.dart'; // Contains SalesmanCard
import 'add_edit_salesman_dialog.dart';

class SalesmenScreen extends ConsumerWidget {
  const SalesmenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salesmen = ref.watch(salesmanProvider);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("Manage Salesmen"),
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
                    showAddEditSalesmanDialog(context, ref);
                  },
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text(
                    "Add Salesman",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Expanded(
                child: ListView.builder(
                  itemCount: salesmen.length,
                  itemBuilder: (context, index) {
                    final salesman = salesmen[index];
                    return SalesmanCard(
                      salesman: salesman,
                      onEdit: () {
                        showAddEditSalesmanDialog(context, ref, salesman: salesman);
                      },
                      onStatusChanged: (val) {
                        ref.read(salesmanProvider.notifier).updateSalesman(
                          salesman.copyWith(isActive: val)
                        );
                      },
                      onDelete: () {
                        ref.read(salesmanProvider.notifier).deleteSalesman(salesman.id);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
