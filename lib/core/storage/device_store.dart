import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:quickdrop/shared/device_model.dart';

class DeviceStore {
  static const _boxName = 'devices';

  Future<Box<String>> get _box async => await Hive.openBox<String>(_boxName);

  Future<void> saveDevice(DeviceInfo device) async {
    final box = await _box;
    await box.put(device.id, jsonEncode(device.toJson()));
  }

  Future<List<DeviceInfo>> getAllDevices() async {
    final box = await _box;
    return box.values.map((v) => DeviceInfo.fromJson(jsonDecode(v))).toList();
  }

  Future<DeviceInfo?> getDevice(String id) async {
    final box = await _box;
    final value = box.get(id);
    if (value == null) return null;
    return DeviceInfo.fromJson(jsonDecode(value));
  }

  Future<void> removeDevice(String id) async {
    final box = await _box;
    await box.delete(id);
  }

  Future<void> clear() async {
    final box = await _box;
    await box.clear();
  }

  Future<void> close() async {
    final box = await _box;
    await box.close();
  }
}
