import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quickdrop/core/storage/device_store.dart';
import 'package:quickdrop/shared/device_model.dart';
import 'package:uuid/uuid.dart';

class PairingNotifier extends StateNotifier<List<DeviceInfo>> {
  final DeviceStore _store;
  static const _uuid = Uuid();

  PairingNotifier(this._store) : super([]) {
    _loadDevices();
  }

  Future<void> _loadDevices() async {
    state = await _store.getAllDevices();
  }

  Future<void> addDevice({
    required String name,
    required DeviceType type,
    required String publicKey,
  }) async {
    final device = DeviceInfo(
      id: _uuid.v4(),
      name: name,
      type: type,
      publicKey: publicKey,
      lastConnected: DateTime.now(),
      status: ConnectionStatus.online,
    );
    await _store.saveDevice(device);
    state = [...state, device];
  }

  Future<void> removeDevice(String id) async {
    await _store.removeDevice(id);
    state = state.where((d) => d.id != id).toList();
  }

  void updateDeviceStatus(String id, ConnectionStatus status) {
    state = state.map((d) {
      if (d.id == id) return d.copyWith(status: status);
      return d;
    }).toList();
  }
}

final deviceListProvider = StateNotifierProvider<PairingNotifier, List<DeviceInfo>>((ref) {
  return PairingNotifier(DeviceStore());
});
