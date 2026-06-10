import 'dart:convert';
import 'dart:typed_data';

enum MessageType {
  text,
  file,
  link,
  pairing_request,
  pairing_confirm,
  clipboard_text,
  file_chunk,
}

class DecodedMessage {
  final MessageType type;
  final Map<String, dynamic>? metadata;
  final int chunkIndex;
  final int totalChunks;
  final Uint8List rawPayload;

  DecodedMessage({
    required this.type,
    this.metadata,
    this.chunkIndex = 0,
    this.totalChunks = 1,
    Uint8List? rawPayload,
  }) : rawPayload = rawPayload ?? Uint8List(0);

  String get payload => utf8.decode(rawPayload);
}

class QuickDropProtocol {
  static const _magic = 'QD';
  static const _version = 1;
  static const _headerSize = 12;

  static Uint8List encodeText(String text) {
    return _encode(MessageType.text, Uint8List.fromList(utf8.encode(text)));
  }

  static Uint8List encodeClipboardText(String text) {
    return _encode(
      MessageType.clipboard_text,
      Uint8List.fromList(utf8.encode(text)),
    );
  }

  static Uint8List encodeLink(String url) {
    return _encode(MessageType.link, Uint8List.fromList(utf8.encode(url)));
  }

  static Uint8List encodeFileMetadata(
      String name, int size, String mimeType) {
    final metadata = jsonEncode({
      'name': name,
      'size': size,
      'mimeType': mimeType,
    });
    final header = _buildHeader(MessageType.file, metadata, Uint8List(0));
    return Uint8List.fromList([...header]);
  }

  static Uint8List encodeFileChunk(
      String fileId, int chunkIndex, int totalChunks, Uint8List chunkData) {
    final metadata = jsonEncode({
      'fileId': fileId,
      'chunkIndex': chunkIndex,
      'totalChunks': totalChunks,
    });
    final header = _buildHeader(MessageType.file_chunk, metadata, chunkData);
    return Uint8List.fromList([...header, ...chunkData]);
  }

  static Uint8List encodePairingRequest(String publicKey, String deviceName) {
    final payload =
        jsonEncode({'publicKey': publicKey, 'deviceName': deviceName});
    return _encode(
      MessageType.pairing_request,
      Uint8List.fromList(utf8.encode(payload)),
    );
  }

  static Uint8List encodePairingConfirm(String publicKey) {
    return _encode(
      MessageType.pairing_confirm,
      Uint8List.fromList(utf8.encode(publicKey)),
    );
  }

  static DecodedMessage decode(Uint8List data) {
    if (data.length < _headerSize) throw FormatException('Packet too short');

    final magic = String.fromCharCodes(data.sublist(0, 2));
    if (magic != _magic) throw FormatException('Invalid magic: $magic');

    final type = _parseType(data[3]);
    final metaLen = data.buffer.asByteData(4, 4).getUint32(0);
    final payloadLen = data.buffer.asByteData(8, 4).getUint32(0);

    int offset = _headerSize;
    Map<String, dynamic>? metadata;
    if (metaLen > 0) {
      if (offset + metaLen > data.length) {
        throw FormatException('Metadata exceeds packet');
      }
      metadata = jsonDecode(
        String.fromCharCodes(data.sublist(offset, offset + metaLen)),
      );
      offset += metaLen;
    }

    if (offset + payloadLen > data.length) {
      throw FormatException('Payload exceeds packet');
    }
    final rawPayload = data.sublist(offset, offset + payloadLen);

    int chunkIndex = 0;
    int totalChunks = 1;
    if (metadata != null) {
      chunkIndex = (metadata['chunkIndex'] as num?)?.toInt() ?? 0;
      totalChunks = (metadata['totalChunks'] as num?)?.toInt() ?? 1;
    }

    return DecodedMessage(
      type: type,
      metadata: metadata,
      rawPayload: rawPayload,
      chunkIndex: chunkIndex,
      totalChunks: totalChunks,
    );
  }

  static MessageType _parseType(int value) {
    if (value < 0 || value >= MessageType.values.length) {
      throw FormatException('Invalid message type: $value');
    }
    return MessageType.values[value];
  }

  static Uint8List _encode(MessageType type, Uint8List payload) {
    final header = _buildHeader(type, '', payload);
    return Uint8List.fromList([...header, ...payload]);
  }

  static List<int> _buildHeader(
      MessageType type, String metadata, Uint8List payload) {
    final metaBytes = utf8.encode(metadata);
    final header = List<int>.filled(_headerSize, 0);
    header[0] = _magic.codeUnitAt(0);
    header[1] = _magic.codeUnitAt(1);
    header[2] = _version;
    header[3] = type.index;
    _writeUint32(header, 4, metaBytes.length);
    _writeUint32(header, 8, payload.length);
    return [...header, ...metaBytes];
  }

  static void _writeUint32(List<int> target, int offset, int value) {
    target[offset] = (value >> 24) & 0xFF;
    target[offset + 1] = (value >> 16) & 0xFF;
    target[offset + 2] = (value >> 8) & 0xFF;
    target[offset + 3] = value & 0xFF;
  }
}
