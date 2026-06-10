import 'package:flutter_test/flutter_test.dart';
import 'package:quickdrop/features/pairing/pair_exchange.dart';

void main() {
  group('PairExchange', () {
    test('should create valid pairing data from device info', () {
      final exchange = PairExchange();
      final data = exchange.createPairingData(
        deviceName: 'My Phone',
        publicKey: 'base64-public-key',
      );
      expect(data, contains('My Phone'));
      expect(data, contains('base64-public-key'));
    });

    test('should parse pairing data correctly', () {
      final exchange = PairExchange();
      final result = exchange.parsePairingData(
        'QD|My Phone|android|base64-public-key',
      );
      expect(result.deviceName, 'My Phone');
      expect(result.publicKey, 'base64-public-key');
      expect(result.deviceType, 'android');
    });

    test('should throw on malformed pairing data', () {
      final exchange = PairExchange();
      expect(
        () => exchange.parsePairingData('invalid-format'),
        throwsFormatException,
      );
    });

    test('should throw on missing fields in pairing data', () {
      final exchange = PairExchange();
      expect(
        () => exchange.parsePairingData('QD|only-name'),
        throwsFormatException,
      );
    });
  });
}
