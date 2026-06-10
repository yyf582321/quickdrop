import 'dart:async';
import 'package:multicast_dns/multicast_dns.dart';

class DeviceDiscovery {
  static const _serviceType = '_quickdrop._tcp.local.';
  MDnsClient? _client;
  StreamSubscription<MdnsService>? _lookupSubscription;
  final _discoveredDevices = StreamController<MdnsService>.broadcast();
  bool _isRunning = false;

  Stream<MdnsService> get onDeviceDiscovered => _discoveredDevices.stream;

  Future<void> startDiscovery() async {
    if (_isRunning) return;
    _client = MDnsClient();
    await _client!.start();
    _isRunning = true;
    _lookupSubscription = _client!
        .lookup(_serviceType, type: ResourceRecordType.pointer)
        .listen(
          (service) {
            if (!_discoveredDevices.isClosed) {
              _discoveredDevices.add(service);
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
    await _client?.stop();
    _client = null;
  }

  void dispose() {
    stopDiscovery();
    _discoveredDevices.close();
  }
}
