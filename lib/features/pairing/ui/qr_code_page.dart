import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:quickdrop/features/pairing/pair_exchange.dart';

class QrCodePage extends StatefulWidget {
  const QrCodePage({super.key});

  @override
  State<QrCodePage> createState() => _QrCodePageState();
}

class _QrCodePageState extends State<QrCodePage> {
  String _pairingData = '';

  @override
  void initState() {
    super.initState();
    _generateQrData();
  }

  void _generateQrData() {
    final exchange = PairExchange();
    _pairingData = exchange.createPairingData(
      deviceName: '我的电脑',
      publicKey: 'waiting-for-keygen',
      deviceType: 'windows',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('配对二维码')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('请用手机扫描此二维码', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 24),
            if (_pairingData.isNotEmpty)
              QrImageView(
                data: _pairingData,
                version: QrVersions.auto,
                size: 250,
                backgroundColor: Colors.white,
              ),
            const SizedBox(height: 24),
            Text(
              '打开手机 QuickDrop → 扫码配对',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: _generateQrData,
              icon: const Icon(Icons.refresh),
              label: const Text('刷新二维码'),
            ),
          ],
        ),
      ),
    );
  }
}
