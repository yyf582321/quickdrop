import 'package:hive_flutter/hive_flutter.dart';

class SettingsStore {
  static const _boxName = 'settings';

  Future<Box> get _box async => await Hive.openBox(_boxName);

  Future<String?> getString(String key) async {
    final box = await _box;
    return box.get(key) as String?;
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
}
