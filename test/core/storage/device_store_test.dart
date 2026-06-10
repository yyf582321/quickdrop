import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:quickdrop/core/storage/device_store.dart';
import 'package:quickdrop/shared/device_model.dart';

void main() {
  setUpAll(() {
    final dir = Directory.systemTemp.createTempSync('hive_test_');
    Hive.init(dir.path);
  });

  setUp(() async {
    // Clean box before each test
    await Hive.deleteBoxFromDisk('devices');
  });

  tearDownAll(() async {
    await Hive.close();
  });

  group('DeviceStore', () {
    test('should store and retrieve devices', () async {
      final store = DeviceStore();
      final device = DeviceInfo(
        id: 'test-id',
        name: 'Test Device',
        type: DeviceType.android,
        publicKey: 'key',
        lastConnected: DateTime.now(),
      );
      await store.saveDevice(device);
      final devices = await store.getAllDevices();
      expect(devices.length, 1);
      expect(devices.first.id, 'test-id');
    });

    test('should remove device by id', () async {
      final store = DeviceStore();
      await store.saveDevice(DeviceInfo(
        id: 'id1', name: 'D1', type: DeviceType.android,
        publicKey: 'k1', lastConnected: DateTime.now(),
      ));
      await store.saveDevice(DeviceInfo(
        id: 'id2', name: 'D2', type: DeviceType.windows,
        publicKey: 'k2', lastConnected: DateTime.now(),
      ));
      await store.removeDevice('id1');
      final devices = await store.getAllDevices();
      expect(devices.length, 1);
      expect(devices.first.id, 'id2');
    });

    test('should return null for unknown device', () async {
      final store = DeviceStore();
      final device = await store.getDevice('nonexistent');
      expect(device, isNull);
    });

    test('should clear all devices', () async {
      final store = DeviceStore();
      await store.saveDevice(DeviceInfo(
        id: 'id1', name: 'D1', type: DeviceType.android,
        publicKey: 'k1', lastConnected: DateTime.now(),
      ));
      await store.clear();
      final devices = await store.getAllDevices();
      expect(devices, isEmpty);
    });
  });
}
