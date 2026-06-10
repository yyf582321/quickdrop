import 'package:flutter/material.dart';
import 'package:quickdrop/features/pairing/ui/qr_code_page.dart';
import 'package:quickdrop/features/pairing/ui/qr_scanner_page.dart';
import 'package:quickdrop/features/file_transfer/ui/file_pick_page.dart';
import 'package:quickdrop/features/file_transfer/ui/transfer_progress.dart';
import 'package:quickdrop/features/clipboard/ui/clipboard_page.dart';
import 'package:quickdrop/features/link_sharing/ui/link_page.dart';
class AppRouter {
  static const String home = '/';
  static const String qrCode = '/qr-code';
  static const String qrScanner = '/qr-scanner';
  static const String filePick = '/file-pick';
  static const String transferProgress = '/transfers';
  static const String clipboard = '/clipboard';
  static const String linkSettings = '/link-settings';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case qrCode:
        return MaterialPageRoute(builder: (_) => const QrCodePage());
      case qrScanner:
        return MaterialPageRoute(builder: (_) => const QrScannerPage());
      case filePick:
        return MaterialPageRoute(builder: (_) => const FilePickPage());
      case transferProgress:
        return MaterialPageRoute(builder: (_) => const TransferProgressPage());
      case clipboard:
        return MaterialPageRoute(builder: (_) => const ClipboardPage());
      case linkSettings:
        return MaterialPageRoute(builder: (_) => const LinkPage());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
