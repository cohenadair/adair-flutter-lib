import 'package:flutter/foundation.dart';

import '../wrappers/shared_preferences_wrapper.dart';
import 'preference_manager.dart';

/// A [PreferenceManager] that stores values in shared preferences.
abstract class SharedPreferenceManager extends PreferenceManager {
  @override
  @protected
  Future<Map<String, dynamic>> load() async {
    final prefs = await SharedPreferencesWrapper.get.sharedPreferences();
    return {for (final key in prefs.getKeys()) key: prefs.get(key)};
  }

  @override
  @protected
  Future<void> save(String key, dynamic value) async {
    final prefs = await SharedPreferencesWrapper.get.sharedPreferences();
    switch (value) {
      case bool():
        await prefs.setBool(key, value);
      case int():
        await prefs.setInt(key, value);
      case double():
        await prefs.setDouble(key, value);
      case String():
        await prefs.setString(key, value);
      case List<String>():
        await prefs.setStringList(key, value);
      default:
        throw ArgumentError("Unsupported type: ${value.runtimeType}", key);
    }
  }

  @override
  @protected
  Future<void> delete(String key) async {
    final prefs = await SharedPreferencesWrapper.get.sharedPreferences();
    await prefs.remove(key);
  }
}
