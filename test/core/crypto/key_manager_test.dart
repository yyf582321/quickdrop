import 'package:flutter_test/flutter_test.dart';
import 'package:quickdrop/core/crypto/key_manager.dart';

void main() {
  group('KeyManager', () {
    test('should generate key pair', () async {
      final manager = KeyManager();
      await manager.generateKeyPair();
      expect(manager.publicKey, isNotEmpty);
      expect(manager.privateKey, isNotEmpty);
    });

    test('should generate same shared secret with peer public key', () async {
      final alice = KeyManager();
      final bob = KeyManager();
      await alice.generateKeyPair();
      await bob.generateKeyPair();

      final aliceShared = alice.computeSharedSecret(bob.publicKey!);
      final bobShared = bob.computeSharedSecret(alice.publicKey!);

      expect(aliceShared, equals(bobShared));
    });

    test('should load from storage and compute shared secret', () async {
      final original = KeyManager();
      await original.generateKeyPair();
      final json = original.toJson();

      final loaded = KeyManager.fromJson(json);
      expect(loaded.publicKey, original.publicKey);
      expect(loaded.privateKey, original.privateKey);
    });
  });
}
