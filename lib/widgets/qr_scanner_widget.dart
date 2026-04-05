import 'package:flutter/material.dart';

/// Placeholder QR scanner widget.
/// Replace the body with a real scanner package (e.g. mobile_scanner) when ready.
class QrScannerWidget extends StatelessWidget {
  final void Function(String code) onScanned;

  const QrScannerWidget({super.key, required this.onScanned});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR Code')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.qr_code_scanner, size: 96),
            const SizedBox(height: 24),
            const Text('Camera preview will appear here.'),
            const SizedBox(height: 24),
            // Simulate a scan for development
            ElevatedButton(
              onPressed: () => onScanned('DEMO01'),
              child: const Text('Simulate Scan (dev)'),
            ),
          ],
        ),
      ),
    );
  }
}
