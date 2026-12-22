import 'package:adair_flutter_lib/managers/manager.dart';
import 'package:adair_flutter_lib/wrappers/shared_preferences_wrapper.dart';
import 'package:material_ui/material_ui.dart';

/// Stores the name and email address a user gives when contacting support, so
/// they don't have to be entered again. Must be initialized with [init].
class ContactInfoManager extends Manager {
  static var _instance = ContactInfoManager._();

  static ContactInfoManager get get => _instance;

  @visibleForTesting
  static void set(ContactInfoManager manager) => _instance = manager;

  @visibleForTesting
  static void reset() => _instance = ContactInfoManager._();

  ContactInfoManager._();

  static const _keyName = "ContactInfoManager.name";
  static const _keyEmail = "ContactInfoManager.email";

  String? _name;
  String? _email;

  String? get name => _name;

  String? get email => _email;

  @override
  Future<void> init() async {
    var prefs = SharedPreferencesWrapper.get.sharedPreferencesAsync();
    _name = await prefs.getString(_keyName);
    _email = await prefs.getString(_keyEmail);
  }

  Future<void> setName(String? name) async {
    _name = name ?? "";
    await SharedPreferencesWrapper.get.sharedPreferencesAsync().setString(
      _keyName,
      _name!,
    );
  }

  Future<void> setEmail(String? email) async {
    _email = email ?? "";
    await SharedPreferencesWrapper.get.sharedPreferencesAsync().setString(
      _keyEmail,
      _email!,
    );
  }

  /// Copies values an app saved before this class existed. Does nothing for a
  /// value that has since been set, or cleared, here.
  Future<void> migrate({String? name, String? email}) async {
    if (_name == null && name != null) {
      await setName(name);
    }
    if (_email == null && email != null) {
      await setEmail(email);
    }
  }
}
