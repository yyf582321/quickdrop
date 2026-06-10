enum DeviceType { android, windows }

enum ConnectionStatus { offline, online, transferring }

class DeviceInfo {
  final String id;
  final String name;
  final DeviceType type;
  final String publicKey;
  final DateTime lastConnected;
  final ConnectionStatus status;

  const DeviceInfo({
    required this.id,
    required this.name,
    required this.type,
    required this.publicKey,
    required this.lastConnected,
    this.status = ConnectionStatus.offline,
  });

  DeviceInfo copyWith({
    String? id,
    String? name,
    DeviceType? type,
    String? publicKey,
    DateTime? lastConnected,
    ConnectionStatus? status,
  }) {
    return DeviceInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      publicKey: publicKey ?? this.publicKey,
      lastConnected: lastConnected ?? this.lastConnected,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'publicKey': publicKey,
        'lastConnected': lastConnected.toIso8601String(),
      };

  factory DeviceInfo.fromJson(Map<String, dynamic> json) => DeviceInfo(
        id: json['id'] as String,
        name: json['name'] as String,
        type: DeviceType.values.byName(json['type'] as String),
        publicKey: json['publicKey'] as String,
        lastConnected: DateTime.parse(json['lastConnected'] as String),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeviceInfo &&
          id == other.id &&
          name == other.name &&
          type == other.type &&
          publicKey == other.publicKey &&
          lastConnected == other.lastConnected &&
          status == other.status;

  @override
  int get hashCode => Object.hash(id, name, type, publicKey, lastConnected, status);
}
