import 'package:adair_flutter_lib/managers/shared_preference_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_utils/stubbed_managers.dart';

class TestPreferenceManager extends SharedPreferenceManager {
  dynamic value(String key) => preferences[key];

  List<String> list(String key) => stringList(key);

  Future<void> set(String key, dynamic value) => put(key, value);

  Future<void> setQuietly(String key, dynamic value) => putLocal(key, value);

  void notifyKey(String key) => notify(key);
}

void main() {
  late StubbedManagers managers;
  late TestPreferenceManager manager;
  late List<String> keys;

  setUp(() {
    managers = StubbedManagers.create();
    when(
      managers.sharedPreferencesWrapper.sharedPreferences(),
    ).thenAnswer((_) => SharedPreferences.getInstance());

    SharedPreferences.setMockInitialValues({});
    manager = TestPreferenceManager();
    keys = [];
    manager.stream.listen(keys.add);
  });

  test("init loads all stored types", () async {
    SharedPreferences.setMockInitialValues({
      "bool": true,
      "int": 1,
      "double": 1.5,
      "string": "a",
      "list": ["a", "b"],
    });
    await manager.init();

    expect(manager.value("bool"), isTrue);
    expect(manager.value("int"), 1);
    expect(manager.value("double"), 1.5);
    expect(manager.value("string"), "a");
    expect(manager.list("list"), ["a", "b"]);
  });

  test("init replaces values in memory", () async {
    await manager.set("int", 1);
    SharedPreferences.setMockInitialValues({"string": "a"});
    await manager.init();

    expect(manager.value("int"), isNull);
    expect(manager.value("string"), "a");
  });

  test("put stores all types", () async {
    await manager.set("bool", true);
    await manager.set("int", 1);
    await manager.set("double", 1.5);
    await manager.set("string", "a");
    await manager.set("list", ["a", "b"]);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool("bool"), isTrue);
    expect(prefs.getInt("int"), 1);
    expect(prefs.getDouble("double"), 1.5);
    expect(prefs.getString("string"), "a");
    expect(prefs.getStringList("list"), ["a", "b"]);
    expect(keys, ["bool", "int", "double", "string", "list"]);
  });

  test("put throws for an unsupported type", () {
    expect(manager.set("map", {"a": 1}), throwsArgumentError);
  });

  test("put can be read before it's stored", () {
    manager.set("int", 1);
    expect(manager.value("int"), 1);
  });

  test("put does nothing when the value is the same", () async {
    await manager.set("list", ["a"]);
    await manager.set("list", ["a"]);
    await manager.set("missing", null);
    await Future.delayed(Duration.zero);
    expect(keys, ["list"]);
  });

  test("put removes the value when null", () async {
    await manager.set("int", 1);
    await manager.set("int", null);
    await Future.delayed(Duration.zero);

    expect(manager.value("int"), isNull);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey("int"), isFalse);
    expect(keys, ["int", "int"]);
  });

  test("putLocal stores without notifying", () async {
    await manager.setQuietly("int", 1);
    await Future.delayed(Duration.zero);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt("int"), 1);
    expect(keys, isEmpty);
  });

  test("notify emits the key", () async {
    manager.notifyKey("int");
    await Future.delayed(Duration.zero);
    expect(keys, ["int"]);
  });

  test("stringList is empty when not set", () {
    expect(manager.list("list"), isEmpty);
  });
}
