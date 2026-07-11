import 'package:flutter/material.dart';
import '../../../../core/theme/app_background.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text("Notifications"),
        ),
        body: const Center(
          child: Text("No new notifications."),
        ),
      ),
    );
  }
}
