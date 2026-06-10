import 'package:flutter_test/flutter_test.dart';
import 'package:quickdrop/shared/device_model.dart';
import 'package:quickdrop/shared/transfer_types.dart';

void main() {
  group('DeviceInfo', () {
    test('should create with required fields', () {
      final device = DeviceInfo(
        id: 'test-id',
        name: 'My Phone',
        type: DeviceType.android,
        publicKey: 'public-key-bytes',
        lastConnected: DateTime.now(),
      );
      expect(device.id, 'test-id');
      expect(device.name, 'My Phone');
      expect(device.type, DeviceType.android);
    });

    test('should serialize and deserialize to/from JSON', () {
      final device = DeviceInfo(
        id: 'test-id',
        name: 'My Phone',
        type: DeviceType.android,
        publicKey: 'public-key-bytes',
        lastConnected: DateTime.parse('2024-06-10T12:00:00Z'),
      );
      final json = device.toJson();
      final restored = DeviceInfo.fromJson(json);
      expect(restored.id, device.id);
      expect(restored.name, device.name);
      expect(restored.type, device.type);
      expect(restored.lastConnected, device.lastConnected);
    });

    test('copyWith should override specific fields', () {
      final device = DeviceInfo(
        id: 'test-id',
        name: 'My Phone',
        type: DeviceType.android,
        publicKey: 'public-key-bytes',
        lastConnected: DateTime.parse('2024-06-10T12:00:00Z'),
      );
      final modified = device.copyWith(
        name: 'New Name',
        status: ConnectionStatus.online,
      );
      expect(modified.id, 'test-id');
      expect(modified.name, 'New Name');
      expect(modified.type, DeviceType.android);
      expect(modified.status, ConnectionStatus.online);
    });

    test('copyWith should keep existing values when no args', () {
      final device = DeviceInfo(
        id: 'test-id',
        name: 'My Phone',
        type: DeviceType.android,
        publicKey: 'public-key-bytes',
        lastConnected: DateTime.parse('2024-06-10T12:00:00Z'),
      );
      final copied = device.copyWith();
      expect(copied.id, device.id);
      expect(copied.name, device.name);
      expect(copied.type, device.type);
      expect(copied.publicKey, device.publicKey);
      expect(copied.lastConnected, device.lastConnected);
      expect(copied.status, device.status);
    });

    test('equality should work with same values', () {
      final time = DateTime.parse('2024-06-10T12:00:00Z');
      final a = DeviceInfo(
        id: 'test-id',
        name: 'My Phone',
        type: DeviceType.android,
        publicKey: 'public-key-bytes',
        lastConnected: time,
      );
      final b = DeviceInfo(
        id: 'test-id',
        name: 'My Phone',
        type: DeviceType.android,
        publicKey: 'public-key-bytes',
        lastConnected: time,
      );
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('inequality with different fields', () {
      final time = DateTime.parse('2024-06-10T12:00:00Z');
      final a = DeviceInfo(
        id: 'id-1',
        name: 'Device A',
        type: DeviceType.android,
        publicKey: 'key-a',
        lastConnected: time,
      );
      final b = DeviceInfo(
        id: 'id-2',
        name: 'Device B',
        type: DeviceType.windows,
        publicKey: 'key-b',
        lastConnected: time,
      );
      expect(a, isNot(equals(b)));
    });
  });

  group('TransferTask', () {
    test('should create with required fields', () {
      final task = TransferTask(
        id: 'task-1',
        deviceId: 'device-1',
        fileName: 'photo.jpg',
        fileSize: 2048,
        direction: TransferDirection.send,
      );
      expect(task.id, 'task-1');
      expect(task.deviceId, 'device-1');
      expect(task.fileName, 'photo.jpg');
      expect(task.fileSize, 2048);
      expect(task.direction, TransferDirection.send);
      expect(task.status, TransferStatus.pending);
      expect(task.progress, 0);
      expect(task.error, isNull);
    });

    test('copyWith should override specific fields', () {
      final task = TransferTask(
        id: 'task-1',
        deviceId: 'device-1',
        fileName: 'photo.jpg',
        fileSize: 2048,
        direction: TransferDirection.send,
      );
      final modified = task.copyWith(
        status: TransferStatus.transferring,
        progress: 0.5,
      );
      expect(modified.id, 'task-1');
      expect(modified.deviceId, 'device-1');
      expect(modified.fileName, 'photo.jpg');
      expect(modified.fileSize, 2048);
      expect(modified.direction, TransferDirection.send);
      expect(modified.status, TransferStatus.transferring);
      expect(modified.progress, 0.5);
    });

    test('equality should work with same values', () {
      final a = TransferTask(
        id: 'task-1',
        deviceId: 'device-1',
        fileName: 'photo.jpg',
        fileSize: 2048,
        direction: TransferDirection.send,
        status: TransferStatus.pending,
        progress: 0,
      );
      final b = TransferTask(
        id: 'task-1',
        deviceId: 'device-1',
        fileName: 'photo.jpg',
        fileSize: 2048,
        direction: TransferDirection.send,
        status: TransferStatus.pending,
        progress: 0,
      );
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('inequality with different fields', () {
      final a = TransferTask(
        id: 'task-1',
        deviceId: 'device-1',
        fileName: 'photo.jpg',
        fileSize: 2048,
        direction: TransferDirection.send,
      );
      final b = TransferTask(
        id: 'task-2',
        deviceId: 'device-2',
        fileName: 'document.pdf',
        fileSize: 4096,
        direction: TransferDirection.receive,
      );
      expect(a, isNot(equals(b)));
    });
  });
}
