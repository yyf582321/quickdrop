import 'dart:convert';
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
          'photo.jpg', 2048, 'image/jpeg');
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
      final packet =
          QuickDropProtocol.encodePairingRequest('pubkey123', 'My Phone');
      final decoded = QuickDropProtocol.decode(packet);
      expect(decoded.type, MessageType.pairing_request);
      final map = jsonDecode(decoded.payload) as Map<String, dynamic>;
      expect(map['publicKey'], 'pubkey123');
      expect(map['deviceName'], 'My Phone');
    });

    test('should reject invalid magic', () {
      expect(
        () => QuickDropProtocol.decode(
            Uint8List.fromList([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0])),
        throwsFormatException,
      );
    });

    test('should reject short packets', () {
      expect(
        () => QuickDropProtocol.decode(Uint8List.fromList([0, 0, 0])),
        throwsFormatException,
      );
    });

    test('should encode and decode clipboard text', () {
      final packet = QuickDropProtocol.encodeClipboardText('clip content');
      final decoded = QuickDropProtocol.decode(packet);
      expect(decoded.type, MessageType.clipboard_text);
      expect(decoded.payload, 'clip content');
    });

    test('should encode and decode pairing confirm', () {
      final packet = QuickDropProtocol.encodePairingConfirm('pubkey');
      final decoded = QuickDropProtocol.decode(packet);
      expect(decoded.type, MessageType.pairing_confirm);
      expect(decoded.payload, 'pubkey');
    });

    test('should handle file chunk binary data', () {
      final binaryData = Uint8List.fromList([0x00, 0xFF, 0x01, 0x02, 0xFE]);
      final packet =
          QuickDropProtocol.encodeFileChunk('file1', 0, 3, binaryData);
      final decoded = QuickDropProtocol.decode(packet);
      expect(decoded.type, MessageType.file_chunk);
      expect(decoded.rawPayload, binaryData);
    });

    test('should reject invalid message type', () {
      final data = Uint8List.fromList(
          [81, 68, 1, 99, 0, 0, 0, 0, 0, 0, 0, 0]); // type 99
      expect(
        () => QuickDropProtocol.decode(data),
        throwsFormatException,
      );
    });

    test('should reject metadata exceeding packet', () {
      // Header says 100 bytes of metadata but packet only has 12 bytes
      final data = Uint8List.fromList(
          [81, 68, 1, 0, 0, 0, 0, 100, 0, 0, 0, 0]);
      expect(
        () => QuickDropProtocol.decode(data),
        throwsFormatException,
      );
    });

    test('should reject payload exceeding packet', () {
      // Header says 100 bytes of payload but packet only has 12 bytes
      final data = Uint8List.fromList(
          [81, 68, 1, 0, 0, 0, 0, 0, 0, 0, 0, 100]);
      expect(
        () => QuickDropProtocol.decode(data),
        throwsFormatException,
      );
    });
  });
}
