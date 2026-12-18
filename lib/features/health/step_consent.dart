import 'package:shared_preferences/shared_preferences.dart';

/// Local gate for optional account-linked step syncing. The server must enforce
/// the same grant before accepting tracking/steps writes.
class StepConsent {
  static const revision = 'health-steps-v1';

  String _key(String uid) => 'health.steps.$uid';
  String _requestKey(String uid) => 'health.steps.requested.$uid';

  Future<bool> granted(String uid) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_key(uid)) == revision;
  }

  Future<void> grant(String uid) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setString(_key(uid), revision)) {
      throw StateError('Step sync consent could not be saved');
    }
  }

  Future<bool> systemRequested(String uid) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_requestKey(uid)) ?? false;
  }

  Future<void> markSystemRequested(String uid) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setBool(_requestKey(uid), true)) {
      throw StateError('Step permission request could not be saved');
    }
  }

  Future<void> withdraw(String uid) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.remove(_key(uid))) {
      throw StateError('Step sync consent could not be removed');
    }
    await preferences.remove(_requestKey(uid));
  }
}
