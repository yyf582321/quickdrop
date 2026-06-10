import 'dart:async';
import 'package:multicast_dns/multicast_dns.dart';

class DeviceDiscovery {
  static const _serviceType = '_quickdrop._tcp.local.';
  MDnsClient? _client;
  StreamSubscription<PtrResourceRecord>? _lookupSubscription;
  final _discoveredDevices = StreamController<PtrResourceRecord>.broadcast();
  bool _isRunning = false;

  Stream<PtrResourceRecord> get onDeviceDiscovered => _discoveredDevices.stream;

  Future<void> startDiscovery() async {
    if (_isRunning) return;
    _client = MDnsClient();
    await _client!.start();
    _isRunning = true;
    _lookupSubscription = _client!
        .lookup<PtrResourceRecord>(
          ResourceRecordQuery.serverPointer(_serviceType),
        )
        .listen(
          (record) {
            if (!_discoveredDevices.isClosed) {
              _discoveredDevices.add(record);
            }
          },
          onError: (error) {
            if (!_discoveredDevices.isClosed) {
              _discoveredDevices.addError(error);
            }
          },
        );
  }

  Future<void> stopDiscovery() async {
    _isRunning = false;
    await _lookupSubscription?.cancel();
    _lookupSubscription = null;
    _client?.stop();
    _client = null;
  }

  void dispose() {
    stopDiscovery();
    _discoveredDevices.close();
  }
}
