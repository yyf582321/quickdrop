import 'dart:convert';
import 'dart:math' show Random;
import 'dart:typed_data';
import 'package:pointycastle/export.dart';

class AesGcmCipher {
  static const _keySize = 32; // AES-256
  static const _nonceSize = 12;
  static const _tagSize = 16;
  static final _rng = Random.secure();

  static String encrypt(String plaintext, String secret) {
    final key = _deriveKey(secret);
    final nonce = _generateNonce();

    final cipher = GCMBlockCipher(AESEngine())
      ..init(true, AEADParameters(
        KeyParameter(key),
        _tagSize * 8,
        nonce,
        Uint8List(0),
      ));

    final input = Uint8List.fromList(utf8.encode(plaintext));
    final output = Uint8List(cipher.getOutputSize(input.length));
    var off = cipher.processBytes(input, 0, input.length, output, 0);
    off += cipher.doFinal(output, off);

    // Output format: nonce(12 bytes) + ciphertext+tag
    final result = Uint8List(_nonceSize + off);
    result.setRange(0, _nonceSize, nonce);
    result.setRange(_nonceSize, result.length, output.sublist(0, off));
    return base64Encode(result);
  }

  static String decrypt(String ciphertext, String secret) {
    final key = _deriveKey(secret);
    final data = Uint8List.fromList(base64Decode(ciphertext));
    final nonce = data.sublist(0, _nonceSize);
    final encrypted = data.sublist(_nonceSize);

    final cipher = GCMBlockCipher(AESEngine())
      ..init(false, AEADParameters(
        KeyParameter(key),
        _tagSize * 8,
        nonce,
        Uint8List(0),
      ));

    final output = Uint8List(cipher.getOutputSize(encrypted.length));
    var off = cipher.processBytes(encrypted, 0, encrypted.length, output, 0);
    off += cipher.doFinal(output, off);

    return utf8.decode(output.sublist(0, off));
  }

  static Uint8List _deriveKey(String secret) {
    final digest = SHA256Digest();
    final input = Uint8List.fromList(utf8.encode(secret));
    return digest.process(input);
  }

  static Uint8List _generateNonce() {
    return Uint8List.fromList(
      List.generate(_nonceSize, (_) => _rng.nextInt(256)),
    );
  }
}
