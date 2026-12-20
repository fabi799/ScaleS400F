import 'package:material_ui/material_ui.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../domain/sync/sync_models.dart';

/// Escáner QR para emparejar Android con el servidor LAN Sync de Windows.
class QrPairingScannerScreen extends StatefulWidget {
  const QrPairingScannerScreen({super.key});

  @override
  State<QrPairingScannerScreen> createState() => _QrPairingScannerScreenState();
}

class _QrPairingScannerScreenState extends State<QrPairingScannerScreen> {
  bool _handled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear QR del PC')),
      body: Stack(
        children: [
          MobileScanner(
            onDetect: (capture) {
              if (_handled) return;
              for (final barcode in capture.barcodes) {
                final raw = barcode.rawValue;
                if (raw == null) continue;
                final parsed = LanPairingPayload.tryParseUri(raw);
                if (parsed != null) {
                  _handled = true;
                  Navigator.of(context).pop(parsed);
                  return;
                }
              }
            },
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Apunta al código QR mostrado en ScaleS400F (Windows → LAN Sync).',
                style: TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
