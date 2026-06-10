import 'dart:async';
import 'package:multicast_dns/multicast_dns.dart';

class DeviceDiscovery {
  static const _serviceType = '_quickdrop._tcp.local.';
  MDnsClient? _client;
  final _discoveredDevices = StreamController<MdnsService>.broadcast();
  bool _isRunning = false;

  Stream<MdnsService> get onDeviceDiscovered => _discoveredDevices.stream;

  Future<void> startDiscovery() async {
    if (_isRunning) return;
    _isRunning = true;
    _client = MDnsClient();
    await _client!.start();
    _client!.lookup(_serviceType, type: ResourceRecordType.pointer).listen(
      (service) {
        if (!_discoveredDevices.isClosed) {
          _discoveredDevices.add(service);
        }
      },
    );
  }

  Future<void> stopDiscovery() async {
    _isRunning = false;
    await _client?.stop();
    _client = null;
  }

  void dispose() {
    _discoveredDevices.close();
  }
}
