import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _done = false;

  void _onDetect(BarcodeCapture cap) {
    if (_done) return;
    if (cap.barcodes.isEmpty) return;
    final barcode = cap.barcodes.first;
    if (barcode.format != BarcodeFormat.qrCode) return;
    final raw = barcode.rawValue;
    if (raw == null || raw.isEmpty) return;
    _done = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) Navigator.of(context).pop<String>(raw);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear QR')),
      body: Stack(
        children: [
          MobileScanner(onDetect: _onDetect),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Solo se aceptan códigos QR. La franquicia del cupón viene en el propio código.',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
