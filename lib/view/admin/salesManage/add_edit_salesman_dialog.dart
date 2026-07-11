import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../model/salesman_model.dart';
import '../../../../viewmodel/salesman_viewmodel.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../firebase_options.dart';
import '../../../../providers/auth_provider.dart';
import '../../../../model/distribution_model.dart';
import '../../../../viewmodel/distribution_viewmodel.dart';

void showAddEditSalesmanDialog(BuildContext context, WidgetRef ref, {Salesman? salesman, String? prefilledDistributionId}) {
  final nameController = TextEditingController(text: salesman?.name ?? '');
  final phoneController = TextEditingController(text: salesman?.phone ?? '');
  final emailController = TextEditingController(text: salesman?.email ?? '');
  final passwordController = TextEditingController(text: salesman?.password ?? '');
  
  // Find initial distribution name if available
  String initialDistributionName = '';
  if (salesman?.distributionId != null && salesman!.distributionId.isNotEmpty) {
    final distributions = ref.read(distributionProvider);
    final dist = distributions.firstWhere((d) => d.id == salesman.distributionId, orElse: () => Distribution(id: '', adminId: '', city: salesman.distributionId));
    initialDistributionName = dist.city;
  } else if (prefilledDistributionId != null && prefilledDistributionId.isNotEmpty) {
    final distributions = ref.read(distributionProvider);
    final dist = distributions.firstWhere((d) => d.id == prefilledDistributionId, orElse: () => Distribution(id: '', adminId: '', city: prefilledDistributionId));
    initialDistributionName = dist.city;
  }
  
  final distributionNameController = TextEditingController(text: initialDistributionName);

  showDialog(
    context: context,
    builder: (context) {
      bool isLoading = false;
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(salesman == null ? "Add Salesman" : "Edit Salesman"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameController, decoration: const InputDecoration(labelText: "Name")),
                  TextField(controller: phoneController, decoration: const InputDecoration(labelText: "Phone")),
                  TextField(controller: emailController, decoration: const InputDecoration(labelText: "Email")),
                  TextField(controller: passwordController, decoration: const InputDecoration(labelText: "Password (Login Credential)")),
                  TextField(controller: distributionNameController, decoration: const InputDecoration(labelText: "Distribution Name")),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
              isLoading
                  ? const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.0),
                      child: CircularProgressIndicator(),
                    )
                  : ElevatedButton(
                      onPressed: () async {
                        if (nameController.text.trim().isEmpty || emailController.text.trim().isEmpty) return;
                        
                        setState(() {
                          isLoading = true;
                        });

                        try {
                          if (salesman == null) {
                            String password = passwordController.text.trim();
                            if (password.length < 6) {
                              password = 'password123'; // Fallback if too short for Firebase
                            }
                            
                            FirebaseApp? app;
                            UserCredential? userCredential;
                            try {
                              try {
                                app = Firebase.app('Secondary');
                              } catch (e) {
                                app = await Firebase.initializeApp(
                                  name: 'Secondary',
                                  options: DefaultFirebaseOptions.currentPlatform,
                                );
                              }
                              
                              userCredential = await FirebaseAuth.instanceFor(app: app)
                                  .createUserWithEmailAndPassword(
                                email: emailController.text.trim(),
                                password: password,
                              );
                            } finally {
                              if (app != null) {
                                await app.delete();
                              }
                            }

                              final adminId = ref.read(currentAdminIdProvider) ?? '';
                              
                              // Intelligently find or create distribution
                              final distName = distributionNameController.text.trim();
                              String resolvedDistributionId = '';
                              
                              if (distName.isNotEmpty) {
                                final distributions = ref.read(distributionProvider);
                                try {
                                  final existingDist = distributions.firstWhere(
                                    (d) => d.city.toLowerCase() == distName.toLowerCase()
                                  );
                                  resolvedDistributionId = existingDist.id;
                                } catch (_) {
                                  resolvedDistributionId = DateTime.now().millisecondsSinceEpoch.toString();
                                  final newDist = Distribution(
                                    id: resolvedDistributionId,
                                    adminId: adminId,
                                    city: distName,
                                  );
                                  ref.read(distributionProvider.notifier).addDistribution(newDist);
                                }
                              }

                              final newSalesman = Salesman(
                                id: userCredential.user!.uid, // Tie their auth UID to their model
                                adminId: adminId,
                                name: nameController.text.trim(),
                                phone: phoneController.text.trim(),
                                email: emailController.text.trim(),
                                profileImage: "assets/images/user2.png", // dummy image
                                isActive: true,
                                password: password,
                                distributionId: resolvedDistributionId,
                              );
                              
                              // We don't await this so the UI doesn't hang if Firestore is syncing offline
                              ref.read(salesmanProvider.notifier).addSalesman(newSalesman);
                          } else {
                            final adminId = ref.read(currentAdminIdProvider) ?? '';
                            final distName = distributionNameController.text.trim();
                            String resolvedDistributionId = salesman.distributionId;
                            
                            if (distName.isNotEmpty) {
                              final distributions = ref.read(distributionProvider);
                              try {
                                final existingDist = distributions.firstWhere(
                                  (d) => d.city.toLowerCase() == distName.toLowerCase()
                                );
                                resolvedDistributionId = existingDist.id;
                              } catch (_) {
                                resolvedDistributionId = DateTime.now().millisecondsSinceEpoch.toString();
                                final newDist = Distribution(
                                  id: resolvedDistributionId,
                                  adminId: adminId,
                                  city: distName,
                                );
                                ref.read(distributionProvider.notifier).addDistribution(newDist);
                              }
                            } else {
                              resolvedDistributionId = '';
                            }

                            await ref.read(salesmanProvider.notifier).updateSalesman(
                              salesman.copyWith(
                                name: nameController.text.trim(),
                                phone: phoneController.text.trim(),
                                email: emailController.text.trim(),
                                password: passwordController.text.trim(),
                                distributionId: resolvedDistributionId,
                              )
                            );
                          }
                          
                          if (context.mounted) Navigator.pop(context);
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                          }
                          setState(() {
                            isLoading = false;
                          });
                        }
                      },
                      child: Text(salesman == null ? "Register" : "Save"),
                    ),
            ],
          );
        }
      );
    },
  );
}
