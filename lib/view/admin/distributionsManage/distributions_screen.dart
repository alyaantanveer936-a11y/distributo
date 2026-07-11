import 'package:distributo/core/theme/app_background.dart';
import 'package:distributo/customWidgets/custom_text_field.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../viewmodel/distribution_viewmodel.dart';
import 'drop_down_card.dart';
import 'add_edit_distribution_dialog.dart';

class DistributionsScreen extends ConsumerStatefulWidget {
  const DistributionsScreen({super.key});

  @override
  ConsumerState<DistributionsScreen> createState() => _DistributionsScreenState();
}

class _DistributionsScreenState extends ConsumerState<DistributionsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final myDistribution = ref.watch(distributionProvider);
    
    final filteredDistributions = myDistribution.where((dist) {
      if (_searchQuery.isEmpty) return true;
      return dist.city.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
    
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text("Manage Distributions")),
        body: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 0, 0, 10),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      showAddEditDistributionDialog(context, ref);
                    },
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text(
                      "Add Distribution",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              CustomTextField(
                controller: _searchController,
                hintText: "Search Distribution.....",
                suffixIcon: const Icon(Icons.search_outlined),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.builder(
                  itemCount: filteredDistributions.length,
                  itemBuilder: (context, index) {
                    return DropDownCard(distribution: filteredDistributions[index]);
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
