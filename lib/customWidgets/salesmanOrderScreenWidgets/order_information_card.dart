import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class OrderInformationCard extends StatelessWidget {
  final String date;
  final String time;
  final String location;
  final bool imageCaptured;

  final VoidCallback onCaptureImage;

  const OrderInformationCard({
    super.key,
    required this.date,
    required this.time,
    required this.location,
    required this.imageCaptured,
    required this.onCaptureImage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.focusedBorder,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Text(
            "Order Information",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              const Icon(Icons.calendar_today_outlined),
              const SizedBox(width: 12),
              Text(date),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              const Icon(Icons.access_time),
              const SizedBox(width: 12),
              Text(time),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              const Icon(Icons.location_on_outlined),
              const SizedBox(width: 12),
              Expanded(
                child: Text(location),
              ),
            ],
          ),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onCaptureImage,
              icon: Icon(
                imageCaptured
                    ? Icons.check_circle
                    : Icons.camera_alt_outlined,
              ),
              label: Text(
                imageCaptured
                    ? "Image Captured"
                    : "Capture Shop Image",
              ),
            ),
          ),
        ],
      ),
    );
  }
}