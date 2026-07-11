import 'package:distributo/view/admin/admin_dashboard.dart';
import 'package:distributo/view/auth/register_screen.dart';
import 'package:distributo/view/salesman/salesman_dashboard.dart';
import 'package:distributo/view/auth/forgot_password_screen.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../core/theme/app_background.dart';
import '../../core/theme/app_colors.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  String selectedRole = 'Admin';
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLoading = false;
  bool isPasswordVisible = false;


  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: Theme.of(context).textTheme.headlineLarge,
                    children: [
                      TextSpan(
                        text:
                            "Take control\n"
                            "of",
                      ),
                      TextSpan(
                        text: " your Distributions",
                        style: TextStyle(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),

                Text(
                  "Sign in to manage your company\n"
                  "track salesmen and achieve\n"
                  "your market goals.",
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                SizedBox(height: 70),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: emailController,
                          decoration: const InputDecoration(
                            hintText: "Enter your Mail",
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TextField(
                          controller: passwordController,
                          obscureText: !isPasswordVisible,
                          decoration: InputDecoration(
                            hintText: "Enter your password",
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              icon: Icon(
                                isPasswordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () {
                                setState(() {
                                  isPasswordVisible = !isPasswordVisible;
                                });
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          value: selectedRole,
                          decoration: const InputDecoration(
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          items: ['Admin', 'Salesman'].map((String role) {
                            return DropdownMenuItem<String>(
                              value: role,
                              child: Text(role),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            setState(() {
                              selectedRole = newValue!;
                            });
                          },
                        ),
                        const SizedBox(height: 8),

                        Align(
                          alignment: Alignment.topRight,
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()));
                            },
                            child: const Text("Forgot password?"),
                          ),
                        ),
                        const SizedBox(height: 11),
                        isLoading
                            ? const CircularProgressIndicator()
                            : ElevatedButton(
                                onPressed: () async {
                                  final email = emailController.text.trim();
                                  final password = passwordController.text.trim();
                                  
                                  if (email.isEmpty || password.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter credentials")));
                                    return;
                                  }

                                  setState(() => isLoading = true);
                                  
                                  try {
                                    await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
                                    
                                    if (!context.mounted) return;

                                    if (selectedRole == 'Admin') {
                                      final user = FirebaseAuth.instance.currentUser;
                                      Map<String, dynamic> adminData = {};
                                      if (user != null) {
                                        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
                                        if (doc.exists) {
                                          adminData = doc.data() as Map<String, dynamic>;
                                          if (!context.mounted) return;
                                          
                                          // Set global admin ID for this session
                                          ref.read(currentAdminIdProvider.notifier).state = user.uid;

                                          Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(builder: (context) => AdminDashboard(adminData: adminData)),
                                          );
                                        } else {
                                          await FirebaseAuth.instance.signOut();
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Access Denied: You are not an Admin!")));
                                        }
                                      }
                                    } else {
                                      // Check if active salesman
                                      final query = await FirebaseFirestore.instance.collection('salesmen').where('email', isEqualTo: email).get();
                                      
                                      if (!context.mounted) return;

                                      if (query.docs.isNotEmpty) {
                                        final salesmanData = query.docs.first.data();
                                        final isActive = salesmanData['isActive'] ?? false;
                                        if (isActive) {
                                          // Set global admin ID from salesman data
                                          ref.read(currentAdminIdProvider.notifier).state = salesmanData['adminId'] ?? '';

                                          Navigator.pushReplacement(
                                            context,
                                            MaterialPageRoute(builder: (context) => SalesmanDashboard(salesmanData: salesmanData)),
                                          );
                                        } else {
                                          FirebaseAuth.instance.signOut();
                                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Account is inactive!")));
                                        }
                                      } else {
                                        FirebaseAuth.instance.signOut();
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Salesman not found")));
                                      }
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Invalid credentials")));
                                    }
                                  } finally {
                                    if (mounted) {
                                      setState(() => isLoading = false);
                                    }
                                  }
                                },
                                child: const Text("Sign In"),
                              ),
                        SizedBox(height: 25),
                        RichText(
                          text: TextSpan(
                            style: Theme.of(context).textTheme.bodyMedium,
                            children: [
                              const TextSpan(text: "Don't have an account? "),
                              TextSpan(
                                text: "Register",
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                                recognizer:
                                    TapGestureRecognizer()
                                      ..onTap = () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder:
                                                (context) => RegisterScreen(),
                                          ),
                                        );
                                      },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
