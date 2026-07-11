import 'package:flutter/material.dart';
import 'dart:convert';

class ProfileCard extends StatelessWidget {
  final String name;
  final String companyName;
  final String role;
  final String? place;
  final String? profileImageUrl;
  final VoidCallback? onImageTap;

  const ProfileCard({
    super.key,
    required this.name,
    required this.companyName,
    required this.role,
    this.place,
    this.profileImageUrl,
    this.onImageTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 170),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),

        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withValues(alpha: .8),
          ],
        ),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,

        children: [
          GestureDetector(
            onTap: onImageTap,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: .15), blurRadius: 12),
                ],
              ),
              child: Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: Colors.white,
                    backgroundImage: profileImageUrl != null && profileImageUrl!.isNotEmpty
                        ? (profileImageUrl!.startsWith('http')
                            ? NetworkImage(profileImageUrl!)
                            : profileImageUrl!.startsWith('assets/')
                                ? AssetImage(profileImageUrl!)
                                : MemoryImage(base64Decode(profileImageUrl!))) as ImageProvider
                        : null,
                    child: profileImageUrl == null || profileImageUrl!.isEmpty
                        ? const Icon(Icons.person, size: 45, color: Colors.blue)
                        : null,
                  ),
                  if (onImageTap != null)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, size: 16, color: Colors.blue),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 4),
                Text(role, style: TextStyle(color: Colors.white, fontSize: 14)),

                const SizedBox(height: 10),

                Container(height: 2, color: Colors.white),

                const SizedBox(height: 10),

                Text(
                  companyName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (place?.isNotEmpty == true) ...[
                  const SizedBox(height: 10),
                  Container(
                    height: 2,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    place!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
