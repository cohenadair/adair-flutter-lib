import 'package:adair_flutter_lib/managers/preference_manager.dart';
import 'package:flutter_test/flutter_test.dart';

/// Stores values instantly.
class TestPreferenceManager extends PreferenceManager {
  @override
  Future<Map<String, dynamic>> load() => Future.value({});

  @override
  Future<void> save(String key, dynamic value) => Future.value();

  @override
  Future<void> delete(String key) => Future.value();

  Future<void> set(String key, dynamic value) => put(key, value);
}

void main() {
  test("put notifies listeners before it completes", () async {
    final manager = TestPreferenceManager();
    final keys = <String>[];
    manager.stream.listen(keys.add);

    await manager.set("a", 1);
    expect(keys, ["a"]);
    await manager.set("a", null);
    expect(keys, ["a", "a"]);
  });
}
