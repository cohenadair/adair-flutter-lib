import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';

import '../utils/log.dart';
import 'manager.dart';

/// Manages a collection of preferences. Values are kept in memory, so they can
/// be read synchronously, and written to storage when they change.
///
/// Subclasses choose where values are stored. See [SharedPreferenceManager]
/// for one that uses shared preferences.
abstract class PreferenceManager extends Manager {
  static const _equality = DeepCollectionEquality();

  @protected
  final Map<String, dynamic> preferences = {};

  final _controller = StreamController<String>.broadcast();

  late final _log = Log("PreferenceManager($runtimeType)");

  /// Emits the key of each preference that changes.
  Stream<String> get stream => _controller.stream;

  /// Returns every stored preference.
  @protected
  Future<Map<String, dynamic>> load();

  /// Writes [value], which is never null, to storage.
  @protected
  Future<void> save(String key, dynamic value);

  /// Deletes the value of [key] from storage.
  @protected
  Future<void> delete(String key);

  /// Loads all preferences, replacing any already in memory.
  @override
  Future<void> init() async {
    final loaded = await load();
    preferences
      ..clear()
      ..addAll(loaded);
  }

  /// Sets [key] to [value], or removes it if [value] is null, and notifies
  /// [stream]. Does nothing if [value] is already set. The new value can be
  /// read immediately; the returned [Future] completes after it's stored and
  /// listeners are notified.
  @protected
  Future<void> put(String key, dynamic value) async {
    if (_equality.equals(preferences[key], value)) {
      return;
    }

    // Values aren't logged because they may be personal data.
    _log.d("Setting key=$key");
    _putInMemory(key, value);
    // Before storing, so listeners are always notified before this completes.
    notify(key);
    await _store(key, value);
  }

  /// Like [put], but always writes, and doesn't notify [stream]. Use to change
  /// several preferences with a single call to [notify].
  @protected
  Future<void> putLocal(String key, dynamic value) {
    _putInMemory(key, value);
    return _store(key, value);
  }

  void _putInMemory(String key, dynamic value) {
    if (value == null) {
      preferences.remove(key);
    } else {
      preferences[key] = value;
    }
  }

  Future<void> _store(String key, dynamic value) =>
      value == null ? delete(key) : save(key, value);

  /// Notifies [stream] listeners that [key] changed, for changes that didn't
  /// go through [put].
  @protected
  void notify(String key) => _controller.add(key);

  /// The list stored at [key], or an empty list if there isn't one.
  @protected
  List<String> stringList(String key) =>
      List<String>.from(preferences[key] ?? const []);
}
