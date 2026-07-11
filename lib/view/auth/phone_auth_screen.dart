import 'package:distributo/customWidgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../admin/admin_dashboard.dart';
import '../salesman/salesman_dashboard.dart';
import '../../core/theme/app_background.dart';
import 'otp_verification_screen.dart';

class PhoneAuthScreen extends ConsumerStatefulWidget {
  final String selectedRole;
  const PhoneAuthScreen({super.key, required this.selectedRole});

  @override
  ConsumerState<PhoneAuthScreen> createState() => _PhoneAuthScreenState();
}

class _PhoneAuthScreenState extends ConsumerState<PhoneAuthScreen> {
  final phoneController = TextEditingController();
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("Phone Authentication"),
          backgroundColor: Colors.transparent,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Enter your phone number to receive an OTP.",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              CustomTextField(
                controller: phoneController,
                hintText: "1234567890",
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: () async {
                          String phone = phoneController.text.trim();
                          if (phone.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter your phone number")));
                            return;
                          }
                          if (!phone.startsWith('+')) {
                            phone = '+$phone';
                          }
                          setState(() => isLoading = true);
                          try {
                            await FirebaseAuth.instance.verifyPhoneNumber(
                              phoneNumber: phone,
                              verificationCompleted: (PhoneAuthCredential credential) async {
                                // Auto-resolution on Android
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
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Phone verified!")));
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
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Phone verified!")));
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
                              },
                              verificationFailed: (FirebaseAuthException e) {
                                if (mounted) {
                                  setState(() => isLoading = false);
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? "Verification failed")));
                                }
                              },
                              codeSent: (String verificationId, int? resendToken) {
                                if (mounted) {
                                  setState(() => isLoading = false);
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(builder: (context) => OtpVerificationScreen(verificationId: verificationId, selectedRole: widget.selectedRole)),
                                  );
                                }
                              },
                              codeAutoRetrievalTimeout: (String verificationId) {
                                // Auto retrieval timeout handling
                              },
                            );
                          } catch (e) {
                            if (context.mounted) {
                              setState(() => isLoading = false);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
                            }
                          }
                        },
                        child: const Text("Send OTP"),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
