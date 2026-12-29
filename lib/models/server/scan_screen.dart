import 'package:evostream/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:splice_ui/splice_ui.dart';

/// Reads a QR code with the camera, and pops with the text in it.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == .android || defaultTargetPlatform == .iOS);

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _found = false;

  void _handleDetect(BarcodeCapture capture) {
    final text = capture.barcodes.firstOrNull?.rawValue;
    // It goes on detecting while the page closes.
    if (text == null || _found) return;
    _found = true;
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: AppPage.fixed(
        title: l10n.scanInvite,
        body: MobileScanner(
          onDetect: _handleDetect,
          errorBuilder: (context, error) => EmptyState(
            icon: Icons.no_photography,
            title: l10n.noCamera,
            description: l10n.noCameraHint,
          ),
        ),
      ),
    );
  }
}
