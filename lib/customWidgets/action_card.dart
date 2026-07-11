import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class ActionCard extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final Color? backgroundColor;
  final String title;
  final String description;
  final String buttonText;
  final Color? buttonColor;
  final VoidCallback? onPressed;

  const ActionCard({
    super.key,
    required this.icon,
    this.iconColor,
    this.backgroundColor,
    required this.title,
    required this.description,
    required this.buttonText,
    this.buttonColor,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final Color effectiveIconColor = iconColor ?? AppColors.primary;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        // Changed to white
        color: Colors.white,

        borderRadius: BorderRadius.circular(20),

        // Changed border only
        border: Border.all(
          color: AppColors.focusedBorder,
          width: 1.5,
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: effectiveIconColor,
            child: Icon(
              icon,
              size: 22,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),

          const SizedBox(height: 6),

          SizedBox(
            height: 36,
            child: Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.3,
              ),
            ),
          ),

          const Spacer(),

          SizedBox(
            width: double.infinity,
            height: 36,
            child: ElevatedButton.icon(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                // Changed to match your Sign Up button
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              icon: const Icon(
                Icons.arrow_forward_ios,
                size: 13,
              ),
              label: Text(
                buttonText,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}