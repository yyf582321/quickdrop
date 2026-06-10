import 'package:flutter_test/flutter_test.dart';
import 'package:quickdrop/shared/device_model.dart';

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
  });
}
