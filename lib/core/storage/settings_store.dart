import 'package:hive_flutter/hive_flutter.dart';

class SettingsStore {
  static const _boxName = 'settings';

  Future<Box<dynamic>> get _box async => await Hive.openBox<dynamic>(_boxName);

  Future<String?> getString(String key, {String? defaultValue}) async {
    final box = await _box;
    final value = box.get(key);
    return value as String? ?? defaultValue;
  }

  Future<void> setString(String key, String value) async {
    final box = await _box;
    await box.put(key, value);
  }

  Future<bool> getBool(String key, {bool defaultValue = false}) async {
    final box = await _box;
    return box.get(key, defaultValue: defaultValue) as bool;
  }

  Future<void> setBool(String key, bool value) async {
    final box = await _box;
    await box.put(key, value);
  }

  Future<void> close() async {
    final box = await _box;
    await box.close();
  }
}
