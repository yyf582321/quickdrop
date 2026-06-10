import 'dart:typed_data';
import 'package:pointycastle/export.dart';
import 'dart:convert';

class KeyManager {
  String? _publicKey;
  String? _privateKey;
  ECDomainParameters? _domainParams;
  ECPrivateKey? _ecPrivateKey;
  ECPublicKey? _ecPublicKey;

  String? get publicKey => _publicKey;
  String? get privateKey => _privateKey;

  Future<void> generateKeyPair() async {
    _domainParams = ECDomainParameters('secp256r1');

    final keyGen = KeyGenerator('EC');
    keyGen.init(ParametersWithRandom(
      ECKeyGeneratorParameters(_domainParams!),
      SecureRandom('Fortuna')
        ..seed(KeyParameter(
          _generateSeed(),
        )),
    ));

    final pair = keyGen.generateKeyPair();
    _ecPrivateKey = pair.privateKey as ECPrivateKey;
    _ecPublicKey = pair.publicKey as ECPublicKey;

    _publicKey = base64Encode(_ecPublicKey!.Q!.getEncoded(false));
    _privateKey = base64Encode(_bigIntToBytes(_ecPrivateKey!.d!));
  }

  String computeSharedSecret(String peerPublicKeyBase64) {
    final peerBytes = base64Decode(peerPublicKeyBase64);
    final peerQ = _domainParams!.curve.decodePoint(peerBytes);

    final agreement = ECDHBasicAgreement()
      ..init(_ecPrivateKey!);
    final secretBigInt = agreement.calculateAgreement(ECPublicKey(peerQ, _domainParams));

    return base64Encode(_bigIntToBytes(secretBigInt));
  }

  Uint8List _generateSeed() {
    final now = DateTime.now().microsecondsSinceEpoch;
    final seed = Uint8List(32);
    for (int i = 0; i < 32; i++) {
      seed[i] = ((now >> (i % 8) * 8) ^ (i * 37)) & 0xFF;
    }
    return seed;
  }

  void loadFromStorage(String publicKey, String privateKey) {
    _publicKey = publicKey;
    _privateKey = privateKey;
    _domainParams = ECDomainParameters('secp256r1');

    final privBytes = base64Decode(privateKey);
    final privD = _bytesToBigInt(privBytes);
    _ecPrivateKey = ECPrivateKey(privD, _domainParams);

    final pubBytes = base64Decode(publicKey);
    final pubQ = _domainParams!.curve.decodePoint(pubBytes);
    _ecPublicKey = ECPublicKey(pubQ, _domainParams);
  }

  Map<String, String> toJson() => {
    'publicKey': _publicKey ?? '',
    'privateKey': _privateKey ?? '',
  };

  static KeyManager fromJson(Map<String, String> json) {
    final km = KeyManager();
    km.loadFromStorage(json['publicKey']!, json['privateKey']!);
    return km;
  }

  static Uint8List _bigIntToBytes(BigInt number) {
    // Encode as unsigned big-endian bytes (32 bytes for secp256r1)
    if (number == BigInt.zero) {
      return Uint8List(32);
    }
    final byteLen = (number.bitLength + 7) >> 3;
    final result = Uint8List(32); // fixed 32 bytes for secp256r1
    for (int i = 0; i < byteLen; i++) {
      result[31 - i] = (number >> (8 * i)).toInt() & 0xFF;
    }
    return result;
  }

  static BigInt _bytesToBigInt(Uint8List bytes) {
    BigInt result = BigInt.zero;
    for (int i = 0; i < bytes.length; i++) {
      result = (result << 8) | BigInt.from(bytes[i]);
    }
    return result;
  }
}
