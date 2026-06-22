// screens/qr_display_screen.dart
// Shows generated QR code for a saved location point

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/location_point.dart';

class QrDisplayScreen extends StatelessWidget {
  final LocationPoint point;

  const QrDisplayScreen({super.key, required this.point});

  @override
  Widget build(BuildContext context) {
    // QR data encodes the point ID — scanner will look it up by ID
    final qrData = 'indoor_nav:${point.id}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Location Saved'),
        backgroundColor: const Color(0xFF0F1923),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Success icon
            const Icon(Icons.check_circle, color: Color(0xFF34A853), size: 64),
            const SizedBox(height: 16),
            Text(
              point.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Total distance: ${point.totalDistance.toStringAsFixed(1)} m  ·  ${point.steps.length} steps',
              style: const TextStyle(color: Colors.white54, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            // QR Code card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1A73E8).withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: QrImageView(
                data: qrData,
                version: QrVersions.auto,
                size: 220.0,
                backgroundColor: Colors.white,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: Color(0xFF0F1923),
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: Color(0xFF0F1923),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Scan this QR code at the location\nto start guided navigation',
              style: TextStyle(color: Colors.white54, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            // Done button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Pop back to the Record screen
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A73E8),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Done', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
