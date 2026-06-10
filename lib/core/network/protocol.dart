import 'dart:convert';
import 'dart:typed_data';

enum MessageType { text, file, link, pairing_request, pairing_confirm, clipboard_text, file_chunk }

class DecodedMessage {
  final MessageType type;
  final String payload;
  final Map<String, dynamic>? metadata;
  final int chunkIndex;
  final int totalChunks;

  DecodedMessage({
    required this.type,
    this.payload = '',
    this.metadata,
    this.chunkIndex = 0,
    this.totalChunks = 1,
  });
}

class QuickDropProtocol {
  static const _magic = 'QD';
  static const _version = 1;

  static Uint8List encodeText(String text) {
    return _encode(MessageType.text, text);
  }

  static Uint8List encodeClipboardText(String text) {
    return _encode(MessageType.clipboard_text, text);
  }

  static Uint8List encodeLink(String url) {
    return _encode(MessageType.link, url);
  }

  static Uint8List encodeFileMetadata(String name, int size, String mimeType) {
    final metadata = jsonEncode({
      'name': name,
      'size': size,
      'mimeType': mimeType,
    });
    final header = _buildHeader(MessageType.file, metadata);
    return Uint8List.fromList(header);
  }

  static Uint8List encodeFileChunk(String fileId, int chunkIndex, int totalChunks, Uint8List chunkData) {
    final metadata = jsonEncode({
      'fileId': fileId,
      'chunkIndex': chunkIndex,
      'totalChunks': totalChunks,
      'size': chunkData.length,
    });
    final header = _buildHeader(MessageType.file_chunk, metadata);
    return Uint8List.fromList([...header, ...chunkData]);
  }

  static Uint8List encodePairingRequest(String publicKey, String deviceName) {
    final metadata = jsonEncode({
      'publicKey': publicKey,
      'deviceName': deviceName,
    });
    final header = _buildHeader(MessageType.pairing_request, metadata);
    return Uint8List.fromList(header);
  }

  static Uint8List encodePairingConfirm(String publicKey) {
    final metadata = jsonEncode({'publicKey': publicKey});
    final header = _buildHeader(MessageType.pairing_confirm, metadata);
    return Uint8List.fromList(header);
  }

  static DecodedMessage decode(Uint8List data) {
    if (data.length < 8) throw FormatException('Packet too short');
    final magic = String.fromCharCodes(data.sublist(0, 2));
    if (magic != _magic) throw FormatException('Invalid magic: $magic');
    final type = MessageType.values[data[3]];
    final metaLen = data.buffer.asByteData(4, 4).getUint32(0);
    int offset = 8;
    Map<String, dynamic>? metadata;
    if (metaLen > 0) {
      metadata = jsonDecode(String.fromCharCodes(data.sublist(offset, offset + metaLen)));
      offset += metaLen;
    }
    final payload = utf8.decode(data.sublist(offset));
    int chunkIndex = 0;
    int totalChunks = 1;
    if (metadata != null) {
      chunkIndex = metadata['chunkIndex'] ?? 0;
      totalChunks = metadata['totalChunks'] ?? 1;
    }
    return DecodedMessage(
      type: type,
      payload: payload,
      metadata: metadata,
      chunkIndex: chunkIndex,
      totalChunks: totalChunks,
    );
  }

  static Uint8List _encode(MessageType type, String payload) {
    final payloadBytes = utf8.encode(payload);
    final header = _buildHeader(type, '');
    return Uint8List.fromList([...header, ...payloadBytes]);
  }

  static List<int> _buildHeader(MessageType type, String metadata) {
    final metaBytes = utf8.encode(metadata);
    final header = List<int>.filled(8, 0);
    header[0] = _magic.codeUnitAt(0);
    header[1] = _magic.codeUnitAt(1);
    header[2] = _version;
    header[3] = type.index;
    header[4] = (metaBytes.length >> 24) & 0xFF;
    header[5] = (metaBytes.length >> 16) & 0xFF;
    header[6] = (metaBytes.length >> 8) & 0xFF;
    header[7] = metaBytes.length & 0xFF;
    return [...header, ...metaBytes];
  }
}
