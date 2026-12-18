import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'auth.dart';
import 'models.dart';
import 'push.dart';
import 'steps.dart';

enum Stage { starting, signedOut, onboarding, ready, failed }

/// Set once in main() (or by a test) before the first screen is built.
late Session session;

/// Who is signed in, in which language, and the connection to the backend.
class Session extends ChangeNotifier {
  Session({required this.auth, required this.steps, http.Client? client, this.clearDiskImages})
      : _client = client ?? http.Client() {
    _bind();
  }

  final AuthGateway auth;
  final StepSource steps;
  final http.Client _client;
  final Future<void> Function()? clearDiskImages;
  final cleanup = <Future<void> Function(String? uid)>{};
  late Api api;
  int generation = 0;
  String? _boundUid;
  String? get uid => auth is AccountIdentity ? (auth as AccountIdentity).uid : null;
  bool current(int epoch) => generation == epoch && uid == _boundUid;
  bool _busy = false;
  bool deletionPending = false;
  String? deletionNotice;
  String _copy(String en, String es) => languageCode == 'es' ? es : en;

  void _bind({bool enabled = true}) {
    final epoch = ++generation;
    _boundUid = uid;
    void check() {
      if (!enabled || !current(epoch)) throw const ApiException('unauthenticated');
    }
    api = Api(client: _ScopedClient(_client, check), language: () => languageCode, token: ({bool refresh = false}) async {
      check();
      final token = await auth.token(refresh: refresh);
      check();
      if (token == null) throw const AuthException(AuthProblem.otherMethod);
      return token;
    })..onRejected = (e) {
      if (current(epoch) && !_busy && !deletionPending) signOut(because: e).ignore();
    };
  }

  Future<void> authenticate(Future<void> Function() signIn, {String? name}) async {
    if (_busy || stage != Stage.signedOut || deletionPending) throw const AuthException(AuthProblem.cancelled);
    _busy = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!await prefs.setBool('auth.interactive', true)) throw StateError('Sign-in checkpoint failed');
      _bind(enabled: false);
      if (auth.signedIn) await auth.signOut();
      await signIn();
      _bind();
      await open(name: name, sendLanguage: true);
      if (!await prefs.remove('auth.interactive')) throw StateError('Sign-in checkpoint failed');
    } catch (_) {
      _bind(enabled: false);
      if (!deletionPending) {
        user = null;
        _to(Stage.signedOut);
        if (auth.signedIn) await auth.signOut();
      }
      rethrow;
    } finally {
      _busy = false;
    }
  }

  Stage stage = Stage.starting;
  Object? error;
  AppUser? user;
  Locale? locale;

  /// Why the user was signed out, shown once on the welcome screen.
  ApiException? signedOutBecause;

  /// Goes up whenever something the tabs show has changed, so they load again.
  final ValueNotifier<int> revision = ValueNotifier(0);

  AppConfig? _config;
  String? _configLanguage;

  String get languageCode => (locale ?? WidgetsBinding.instance.platformDispatcher.locale).languageCode == 'es' ? 'es' : 'en';

  void changed() => revision.value++;

  Future<void> start() async {
    _bind();
    _to(Stage.starting);
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString('locale') case final saved?) locale = Locale(saved);
    try {
      if (prefs.containsKey('auth.cleanup') || prefs.getBool('auth.interactive') == true) {
        await signOut();
        return;
      }
      if (!auth.signedIn) return _to(Stage.signedOut);
      await open();
    } catch (e) {
      if (stage != Stage.signedOut && !_busy) {
        error = e;
        _to(Stage.failed);
      }
    }
  }

  /// Tell the backend who signed in. Creates the account in MySQL the first time.
  Future<void> open({String? name, bool sendLanguage = false}) async {
    if (!auth.signedIn) throw const AuthException(AuthProblem.otherMethod);
    final epoch = generation;
    final prefs = await SharedPreferences.getInstance();
    if (!current(epoch)) throw const AuthException(AuthProblem.cancelled);
    if (uid != null && prefs.containsKey('deletion.$uid')) {
      deletionPending = true;
      _bind(enabled: false);
      _to(Stage.signedOut);
      return;
    }
    final bound = api;
    final result = await bound.post('auth/session', {
      'timezone': ?await _timezone(),
      'name': ?name,
      if (sendLanguage) 'locale': languageCode,
    });
    if (!current(epoch)) throw const AuthException(AuthProblem.cancelled);
    await setUser(AppUser(result.map));
    if (!current(epoch)) throw const AuthException(AuthProblem.cancelled);
    signedOutBecause = null;
    deletionNotice = null;
    _to(user!.onboarded ? Stage.ready : Stage.onboarding);
  }

  Future<String?> _timezone() async {
    try {
      return (await FlutterTimezone.getLocalTimezone()).identifier;
    } catch (_) {
      return null; // The server keeps the time zone it already knows.
    }
  }

  Future<void> setUser(AppUser value) async {
    if (!auth.signedIn || deletionPending || stage == Stage.failed || (user != null && user!.id != value.id)) throw const AuthException(AuthProblem.otherMethod);
    user = value;
    locale = Locale(value.locale);
    notifyListeners();
    await (await SharedPreferences.getInstance()).setString('locale', value.locale);
  }

  Future<void> refreshUser() async => setUser(AppUser((await api.get('profile')).map));

  void finishOnboarding() {
    if (stage == Stage.onboarding && user != null) _to(Stage.ready);
  }

  /// Before sign-in the choice is kept on the phone, afterwards in the account.
  Future<void> setLanguage(String code) async {
    if (user != null) {
      await setUser(AppUser((await api.put('profile', {'locale': code})).map));
    } else {
      locale = Locale(code);
      await (await SharedPreferences.getInstance()).setString('locale', code);
      notifyListeners();
    }
    changed();
  }

  Future<AppConfig> publicConfig() async {
    final public = Api(client: _client, language: () => languageCode, token: ({bool refresh = false}) async => null);
    return AppConfig((await public.get('config')).map);
  }

  /// App texts and option lists in the current language.
  Future<AppConfig> config() async {
    if (_config == null || _configLanguage != languageCode) {
      final language = languageCode;
      final epoch = generation;
      final loaded = AppConfig((await api.get('config')).map);
      if (!current(epoch)) throw const AuthException(AuthProblem.cancelled);
      _config = loaded;
      _configLanguage = language;
    }
    return _config!;
  }

  void _isolate() {
    _bind(enabled: false);
    user = null;
    _config = null;
    _configLanguage = null;
    PaintingBinding.instance.imageCache..clear()..clearLiveImages();
  }

  Future<void> _clearLocal(String? owner) async {
    await Future.wait([
      for (final hook in cleanup.toList()) Future.sync(() => hook(owner)),
      (clearDiskImages ?? CachedNetworkImageProvider.defaultCacheManager.emptyCache)(),
      SharedPreferences.getInstance().then((p) async {
        if (p.containsKey('steps_asked') && !await p.remove('steps_asked')) {
          throw StateError('Preference removal failed');
        }
      }),
    ]);
  }

  // Only this cleanup request can use the departing identity after isolation.
  Api _ownerApi(String? owner) => Api(client: _ScopedClient(_client, () {
    if (uid != owner) throw const AuthException(AuthProblem.otherMethod);
  }), language: () => languageCode,
    token: ({bool refresh = false}) async {
      if (uid != owner) throw const AuthException(AuthProblem.otherMethod);
      final token = await auth.token(refresh: refresh);
      if (token == null || uid != owner) throw const AuthException(AuthProblem.otherMethod);
      return token;
    });

  Future<void> signOut({ApiException? because}) async {
    if (_busy) return;
    _busy = true;
    final owner = _boundUid;
    _isolate();
    deletionPending = false;
    signedOutBecause = because;
    _to(Stage.starting);
    try {
      final prefs = await SharedPreferences.getInstance();
      final departing = prefs.getString('auth.cleanup') ?? owner;
      try {
        if (!await prefs.setString('auth.cleanup', departing ?? '')) throw StateError('Sign-out checkpoint failed');
        await Future.wait([Push.stop(_ownerApi(departing)), _clearLocal(departing)]);
      } finally {
        await auth.signOut();
      }
      await prefs.remove('auth.interactive');
      await prefs.remove('auth.cleanup');
      _to(Stage.signedOut);
    } catch (e) {
      error = e;
      _to(Stage.failed);
    } finally {
      _busy = false;
    }
  }

  Future<void> deleteAccount({String? password}) async {
    if (_busy) throw const AuthException(AuthProblem.cancelled);
    final owner = uid;
    if (owner == null || owner != _boundUid || (!deletionPending && user == null)) {
      throw const AuthException(AuthProblem.otherMethod);
    }
    _busy = true;
    final key = 'deletion.$owner';
    try {
      Future<void> Function()? revoke;
      if (auth case final DeletionAuthorization provider) {
        revoke = await provider.authorizeDeletion(password: password);
      } else {
        await auth.confirmIdentity(password: password);
      }
      if (owner != uid) throw const AuthException(AuthProblem.otherMethod);
      final prefs = await SharedPreferences.getInstance();
      final profileRemoved = prefs.getString(key) == 'firebase';
      if (!profileRemoved && !await prefs.setString(key, 'profile')) throw StateError('Deletion checkpoint failed');
      deletionPending = true;
      _isolate();
      _to(Stage.signedOut);
      final bound = _ownerApi(owner);
      await Future.wait([Push.stop(bound), _clearLocal(owner)]);
      if (!profileRemoved) await revoke?.call();
      if (!profileRemoved) {
        await bound.delete('profile');
        if (!await prefs.setString(key, 'firebase')) throw StateError('Deletion checkpoint failed');
      }
      if (owner != uid) throw const AuthException(AuthProblem.otherMethod);
      await auth.deleteUser();
      // Firebase delete signs out the identity. SDK sign-out is supplemental.
      if (auth.signedIn) await auth.signOut();
      if (!await prefs.remove(key)) throw StateError('Deletion checkpoint removal failed');
      deletionPending = false;
      deletionNotice = _copy('Your profile and sign-in were removed.', 'Se eliminaron tu perfil y tu acceso.');
    } catch (e) {
      if (deletionPending) {
        deletionNotice = _copy('Deletion is incomplete. Retry with the same account.',
          'La eliminación está incompleta. Vuelve a intentarlo con la misma cuenta.');
      }
      rethrow;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  void _to(Stage next) {
    stage = next;
    notifyListeners();
  }
}

// Check the scope at dispatch and response consumption, including retries.
class _ScopedClient extends http.BaseClient {
  _ScopedClient(this.inner, this.check);
  final http.Client inner;
  final void Function() check;
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    check();
    final response = await inner.send(request);
    final bytes = await response.stream.toBytes();
    check();
    return http.StreamedResponse(Stream.value(bytes), response.statusCode, headers: response.headers);
  }
}
