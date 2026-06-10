class PairingParseResult {
  final String deviceName;
  final String deviceType;
  final String publicKey;
  PairingParseResult({
    required this.deviceName,
    required this.deviceType,
    required this.publicKey,
  });
}

class PairExchange {
  static const _prefix = 'QD|';

  String createPairingData({
    required String deviceName,
    required String publicKey,
    String deviceType = 'android',
  }) {
    return '$_prefix$deviceName|$deviceType|$publicKey';
  }

  PairingParseResult parsePairingData(String data) {
    if (!data.startsWith(_prefix)) {
      throw FormatException('Invalid pairing data format');
    }
    final parts = data.substring(_prefix.length).split('|');
    if (parts.length < 3) {
      throw FormatException('Missing fields in pairing data');
    }
    return PairingParseResult(
      deviceName: parts[0],
      deviceType: parts[1],
      publicKey: parts.sublist(2).join('|'), // publicKey may contain '|' in base64
    );
  }
}
