enum TransferDirection { send, receive }
enum TransferStatus { pending, transferring, completed, failed, paused }
enum MessageType { file, text, link, pairing_request, pairing_confirm }

class TransferTask {
  final String id;
  final String deviceId;
  final String fileName;
  final int fileSize;
  final TransferDirection direction;
  final TransferStatus status;
  final double progress;
  final String? error;

  const TransferTask({
    required this.id,
    required this.deviceId,
    required this.fileName,
    required this.fileSize,
    required this.direction,
    this.status = TransferStatus.pending,
    this.progress = 0,
    this.error,
  });

  TransferTask copyWith({
    String? id,
    TransferStatus? status,
    double? progress,
    String? error,
  }) {
    return TransferTask(
      id: id ?? this.id,
      deviceId: deviceId,
      fileName: fileName,
      fileSize: fileSize,
      direction: direction,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      error: error ?? this.error,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransferTask &&
          id == other.id &&
          deviceId == other.deviceId &&
          fileName == other.fileName &&
          fileSize == other.fileSize &&
          direction == other.direction &&
          status == other.status &&
          progress == other.progress &&
          error == other.error;

  @override
  int get hashCode =>
      Object.hash(id, deviceId, fileName, fileSize, direction, status, progress, error);
}
