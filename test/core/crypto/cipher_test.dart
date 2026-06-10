import 'package:flutter_test/flutter_test.dart';
import 'package:quickdrop/core/crypto/cipher.dart';

void main() {
  group('AesGcmCipher', () {
    test('should encrypt and decrypt text', () {
      final secret = 'my-shared-secret-32-bytes-long!';
      final original = 'Hello QuickDrop!';
      final encrypted = AesGcmCipher.encrypt(original, secret);
      expect(encrypted, isNot(equals(original)));
      final decrypted = AesGcmCipher.decrypt(encrypted, secret);
      expect(decrypted, equals(original));
    });

    test('should produce different ciphertext each time (nonce)', () {
      final secret = 'same-secret-key-here-1234567';
      final original = 'Same message';
      final c1 = AesGcmCipher.encrypt(original, secret);
      final c2 = AesGcmCipher.encrypt(original, secret);
      expect(c1, isNot(equals(c2)));
    });

    test('should handle empty string', () {
      final secret = 'test-secret-key-for-testing';
      final encrypted = AesGcmCipher.encrypt('', secret);
      final decrypted = AesGcmCipher.decrypt(encrypted, secret);
      expect(decrypted, isEmpty);
    });

    test('should fail with wrong secret', () {
      final secret = 'correct-secret-key-12345678';
      final encrypted = AesGcmCipher.encrypt('Hello', secret);
      expect(
        () => AesGcmCipher.decrypt(encrypted, 'wrong-secret-key-123456789'),
        throwsA(isA<Exception>()),
      );
    });
  });
}
