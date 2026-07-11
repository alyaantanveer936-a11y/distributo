import 'package:distributo/customWidgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../admin/admin_dashboard.dart';
import '../salesman/salesman_dashboard.dart';
import '../../core/theme/app_background.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  final String verificationId;
  final String selectedRole;
  const OtpVerificationScreen({super.key, required this.verificationId, required this.selectedRole});

  @override
  ConsumerState<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final otpController = TextEditingController();
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("Verify OTP"),
          backgroundColor: Colors.transparent,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Enter the 6-digit code sent to your phone.",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              CustomTextField(
                controller: otpController,
                hintText: "000000",
                prefixIcon: Icons.lock_outline,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: () async {
                          if (otpController.text.trim().length != 6) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter a valid 6-digit OTP")));
                            return;
                          }
                          setState(() => isLoading = true);
                          try {
                            PhoneAuthCredential credential = PhoneAuthProvider.credential(
                              verificationId: widget.verificationId,
                              smsCode: otpController.text.trim(),
                            );
                            await FirebaseAuth.instance.signInWithCredential(credential);
                            if (!context.mounted) return;

                            final user = FirebaseAuth.instance.currentUser;
                            if (user != null && user.phoneNumber != null) {
                              if (widget.selectedRole == 'Admin') {
                                final query = await FirebaseFirestore.instance.collection('users').where('phone', isEqualTo: user.phoneNumber).get();
                                if (query.docs.isNotEmpty) {
                                  final adminData = query.docs.first.data();
                                  if (!context.mounted) return;
                                  ref.read(currentAdminIdProvider.notifier).state = query.docs.first.id;
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Phone verification successful!")));
                                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => AdminDashboard(adminData: adminData)), (route) => false);
                                } else {
                                  await FirebaseAuth.instance.signOut();
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Phone not registered as Admin!")));
                                }
                              } else {
                                final query = await FirebaseFirestore.instance.collection('salesmen').where('phone', isEqualTo: user.phoneNumber).get();
                                if (query.docs.isNotEmpty) {
                                  final salesmanData = query.docs.first.data();
                                  if (salesmanData['isActive'] == true) {
                                    if (!context.mounted) return;
                                    ref.read(currentAdminIdProvider.notifier).state = salesmanData['adminId'] ?? '';
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Phone verification successful!")));
                                    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => SalesmanDashboard(salesmanData: salesmanData)), (route) => false);
                                  } else {
                                    await FirebaseAuth.instance.signOut();
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Salesman account is inactive!")));
                                  }
                                } else {
                                  await FirebaseAuth.instance.signOut();
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Phone not registered as Salesman!")));
                                }
                              }
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                            }
                          } finally {
                            if (mounted) {
                              setState(() => isLoading = false);
                            }
                          }
                        },
                        child: const Text("Verify"),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
