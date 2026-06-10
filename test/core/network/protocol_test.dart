import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickdrop/core/network/protocol.dart';

void main() {
  group('QuickDropProtocol', () {
    test('should encode and decode text message', () {
      final packet = QuickDropProtocol.encodeText('hello');
      final decoded = QuickDropProtocol.decode(packet);
      expect(decoded.type, MessageType.text);
      expect(decoded.payload, 'hello');
    });

    test('should encode and decode file metadata', () {
      final packet = QuickDropProtocol.encodeFileMetadata(
        'photo.jpg', 2048, 'image/jpeg',
      );
      final decoded = QuickDropProtocol.decode(packet);
      expect(decoded.type, MessageType.file);
      expect(decoded.metadata!['name'], 'photo.jpg');
      expect(decoded.metadata!['size'], 2048);
    });

    test('should encode and decode link', () {
      final packet = QuickDropProtocol.encodeLink('https://example.com');
      final decoded = QuickDropProtocol.decode(packet);
      expect(decoded.type, MessageType.link);
      expect(decoded.payload, 'https://example.com');
    });

    test('should handle empty payload gracefully', () {
      final packet = QuickDropProtocol.encodeText('');
      final decoded = QuickDropProtocol.decode(packet);
      expect(decoded.payload, '');
    });

    test('should encode and decode pairing request', () {
      final packet = QuickDropProtocol.encodePairingRequest('pubkey123', 'My Phone');
      final decoded = QuickDropProtocol.decode(packet);
      expect(decoded.type, MessageType.pairing_request);
      expect(decoded.metadata!['publicKey'], 'pubkey123');
      expect(decoded.metadata!['deviceName'], 'My Phone');
    });

    test('should reject invalid magic', () {
      expect(
        () => QuickDropProtocol.decode(Uint8List.fromList([0, 0, 0, 0, 0, 0, 0, 0])),
        throwsFormatException,
      );
    });

    test('should reject short packets', () {
      expect(
        () => QuickDropProtocol.decode(Uint8List.fromList([0, 0, 0])),
        throwsFormatException,
      );
    });
  });
}
