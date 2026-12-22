import 'package:adair_flutter_lib/managers/contact_info_manager.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import '../mocks/mocks.mocks.dart';
import '../test_utils/stubbed_managers.dart';

void main() {
  late StubbedManagers managers;
  late MockSharedPreferencesAsync prefs;

  setUp(() async {
    managers = await StubbedManagers.create();
    prefs = MockSharedPreferencesAsync();
    when(prefs.getString(any)).thenAnswer((_) async => null);
    when(prefs.setString(any, any)).thenAnswer((_) async {});
    when(
      managers.sharedPreferencesWrapper.sharedPreferencesAsync(),
    ).thenReturn(prefs);
    ContactInfoManager.reset();
  });

  test("init loads the saved name and email", () async {
    when(
      prefs.getString("ContactInfoManager.name"),
    ).thenAnswer((_) async => "Name");
    when(
      prefs.getString("ContactInfoManager.email"),
    ).thenAnswer((_) async => "a@b.com");

    await ContactInfoManager.get.init();

    expect(ContactInfoManager.get.name, "Name");
    expect(ContactInfoManager.get.email, "a@b.com");
  });

  test("setName saves the value", () async {
    await ContactInfoManager.get.setName("Name");
    expect(ContactInfoManager.get.name, "Name");
    verify(prefs.setString("ContactInfoManager.name", "Name")).called(1);
  });

  test("setName saves an empty string for null", () async {
    await ContactInfoManager.get.setName(null);
    verify(prefs.setString("ContactInfoManager.name", "")).called(1);
  });

  test("setEmail saves the value", () async {
    await ContactInfoManager.get.setEmail("a@b.com");
    expect(ContactInfoManager.get.email, "a@b.com");
    verify(prefs.setString("ContactInfoManager.email", "a@b.com")).called(1);
  });

  test("setEmail saves an empty string for null", () async {
    await ContactInfoManager.get.setEmail(null);
    verify(prefs.setString("ContactInfoManager.email", "")).called(1);
  });

  test("migrate copies values when nothing is saved", () async {
    await ContactInfoManager.get.migrate(name: "Name", email: "a@b.com");
    expect(ContactInfoManager.get.name, "Name");
    expect(ContactInfoManager.get.email, "a@b.com");
  });

  test("migrate does not replace cleared values", () async {
    await ContactInfoManager.get.setName(null);
    await ContactInfoManager.get.setEmail(null);

    await ContactInfoManager.get.migrate(name: "Name", email: "a@b.com");

    expect(ContactInfoManager.get.name, "");
    expect(ContactInfoManager.get.email, "");
  });

  test("migrate does nothing without old values", () async {
    await ContactInfoManager.get.migrate();
    verifyNever(prefs.setString(any, any));
  });
}
