import 'package:flutter/material.dart';
import '../../../../core/theme/app_background.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../auth/login_page.dart';

class SalesmanSettingsScreen extends StatefulWidget {
  const SalesmanSettingsScreen({super.key});

  @override
  State<SalesmanSettingsScreen> createState() => _SalesmanSettingsScreenState();
}

class _SalesmanSettingsScreenState extends State<SalesmanSettingsScreen> {
  bool _notificationsEnabled = true;

  void _showPrivacyPolicy() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Privacy Policy"),
        content: const SingleChildScrollView(
          child: Text(
            "Privacy Policy\n\n"
            "Your privacy is important to us. This application collects minimal data necessary to function, such as your user profile and order data. We do not sell your personal data to third parties. Data is stored securely on Google Cloud (Firebase). By using this app, you consent to our data practices.\n\n"
            "Effective Date: January 1, 2026",
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  void _logout() async {
    await FirebaseAuth.instance.signOut();
    await GoogleSignIn.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("Settings"),
        ),
        body: ListView(
          padding: const EdgeInsets.all(15.0),
          children: [
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text("Language"),
              subtitle: const Text("English (US)"),
              trailing: const Icon(Icons.check, color: Colors.green),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.security),
              title: const Text("Security & Privacy"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: _showPrivacyPolicy,
            ),
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text("Notifications"),
              trailing: Switch(
                value: _notificationsEnabled, 
                onChanged: (val) {
                  setState(() {
                    _notificationsEnabled = val;
                  });
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: _logout,
            ),
          ],
        ),
      ),
    );
  }
}
