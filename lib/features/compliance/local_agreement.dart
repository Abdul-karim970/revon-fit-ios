import 'package:shared_preferences/shared_preferences.dart';

/// Remembers the registration UI agreement for this account on this device.
/// The server remains responsible for any required authoritative consent record.
class LocalAgreement {
  static const version = 'registration-agreement-v1';

  static String _key(String uid) => 'agreement.$uid';

  static Future<bool> accepted(String uid) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_key(uid)) == version;
  }

  static Future<void> save(String uid) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setString(_key(uid), version)) {
      throw StateError('Agreement could not be saved');
    }
  }
}
