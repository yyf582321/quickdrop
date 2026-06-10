import 'dart:convert';
import 'dart:typed_data';
import 'package:pointycastle/export.dart';

class AesGcmCipher {
  static const _keySize = 32; // AES-256
  static const _nonceSize = 12;
  static const _tagSize = 16;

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

    final input = utf8.encode(plaintext) as Uint8List;
    final output = Uint8List(cipher.getOutputSize(input.length));
    final len = cipher.processBytes(input, 0, input.length, output, 0);
    cipher.doFinal(output, len);

    // Output format: nonce(12 bytes) + ciphertext+tag
    final result = Uint8List(_nonceSize + output.length);
    result.setRange(0, _nonceSize, nonce);
    result.setRange(_nonceSize, result.length, output);
    return base64Encode(result);
  }

  static String decrypt(String ciphertext, String secret) {
    final key = _deriveKey(secret);
    final data = base64Decode(ciphertext) as Uint8List;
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
    final len = cipher.processBytes(encrypted, 0, encrypted.length, output, 0);
    cipher.doFinal(output, len);

    return utf8.decode(output);
  }

  static Uint8List _deriveKey(String secret) {
    if (secret.length >= _keySize) {
      return utf8.encode(secret.substring(0, _keySize)) as Uint8List;
    }
    // Pad with zeros if too short
    final key = Uint8List(_keySize);
    final secretBytes = utf8.encode(secret);
    key.setRange(0, secretBytes.length, secretBytes);
    return key;
  }

  static Uint8List _generateNonce() {
    final rng = SecureRandom('Fortuna')
      ..seed(KeyParameter(Uint8List.fromList(
        List.generate(32, (_) => DateTime.now().microsecondsSinceEpoch & 0xFF),
      )));
    return rng.nextBytes(_nonceSize);
  }
}
