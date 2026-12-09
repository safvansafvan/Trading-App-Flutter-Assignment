import 'package:shared_preferences/shared_preferences.dart';

/// Thin typed wrapper around [SharedPreferences]. Data sources depend on this
/// class (never on the plugin directly) so persistence can be swapped or faked
/// in tests.
class LocalStorage {
  SharedPreferences? _pref;

  Future<void> initStorage() async {
    _pref = await SharedPreferences.getInstance();
  }

  String? getString(String key) => _pref?.getString(key);

  Future<bool> setString(String key, String value) async =>
      await _pref?.setString(key, value) ?? false;

  int? getInt(String key) => _pref?.getInt(key);

  Future<bool> setInt(String key, int value) async =>
      await _pref?.setInt(key, value) ?? false;

  bool containsKey(String key) => _pref?.containsKey(key) ?? false;

  Future<bool> remove(String key) async => await _pref?.remove(key) ?? false;
}
