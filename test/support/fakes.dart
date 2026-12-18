import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:revon_fit/core/api.dart';
import 'package:revon_fit/core/auth.dart';
import 'package:revon_fit/core/session.dart';
import 'package:revon_fit/core/steps.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeAuth implements AuthGateway {
  FakeAuth({this.signedIn = true, this.provider = 'google.com'});

  @override
  bool signedIn;
  @override
  bool emailVerified = true;
  @override
  String provider;
  final calls = <String>[];

  Future<void> _log(String call) async => calls.add(call);

  @override
  Future<String?> token({bool refresh = false}) async => signedIn ? (refresh ? 'fresh' : 'token') : null;
  @override
  Future<void> register(String email, String password) async {
    calls.add('register $email');
    signedIn = true;
  }

  @override
  Future<void> signIn(String email, String password) async => throw const AuthException(AuthProblem.wrongPassword);
  @override
  Future<void> google() async => signedIn = true;
  @override
  Future<void> apple() async => signedIn = true;
  @override
  Future<void> sendReset(String email) => _log('reset $email');
  @override
  Future<void> sendVerification() => _log('verify');
  @override
  Future<void> reload() => _log('reload');
  @override
  Future<void> confirmIdentity({String? password}) => _log('confirm $password');
  @override
  Future<void> deleteUser() => _log('delete');
  @override
  Future<void> signOut() async => signedIn = false;
}

class FakeSteps implements StepSource {
  FakeSteps([this.current = StepsState.connected]);

  StepsState current;

  @override
  Future<StepsState> state() async => current;
  @override
  Future<bool> connect() async {
    current = StepsState.connected;
    return true;
  }

  @override
  Future<void> sync() async {}

  @override
  Future<void> disconnect() async => current = StepsState.notConnected;
}

typedef Call = ({String method, String path, Map<String, String> query, Json body, Map<String, String> headers});

/// Answers with recorded responses of the real backend, in the language the app asks for.
class FakeServer {
  final calls = <Call>[];

  /// Set to answer one request differently.
  http.Response? Function(http.Request)? override;

  static final _recorded = {
    for (final code in ['en', 'es']) code: jsonDecode(File('test/support/fixtures-$code.json').readAsStringSync()) as Json,
  };

  late final http.Client client = MockClient((request) async {
    final path = request.url.path.replaceFirst('/api/v1/', '');
    calls.add((
      method: request.method,
      path: path,
      query: request.url.queryParameters,
      body: request.body.isEmpty ? {} : jsonDecode(request.body) as Json,
      headers: request.headers,
    ));
    final special = override?.call(request);
    if (special != null) return special;
    final answer = _find(_recorded[request.headers['Accept-Language']]!, request.method, path);
    if (answer == null) fail('The backend has no ${request.method} $path');
    // The recording is of a new user. Tests start with someone who has finished the first steps.
    if (path == 'auth/session') {
      return changed('POST auth/session', {'onboarding_completed': true}, language: request.headers['Accept-Language']!);
    }
    return http.Response.bytes(utf8.encode(jsonEncode(answer)), 200);
  });

  static Object? _find(Json recorded, String method, String path) {
    if (recorded['$method $path'] case final exact?) return exact;
    for (final e in recorded.entries) {
      final pattern = e.key.replaceAllMapped(RegExp(r'\{\w+\}'), (_) => r'[\w-]+');
      if (RegExp('^$pattern\$').hasMatch('$method $path')) return e.value;
    }
    return null;
  }

  Call last(String method, String path) => calls.lastWhere((c) => c.method == method && c.path == path);
}

/// The answer the backend gives, with parts of `data` changed.
http.Response changed(String key, Json data, {String language = 'en'}) {
  final answer = jsonDecode(jsonEncode(FakeServer._recorded[language]![key])) as Json;
  (answer['data'] as Json).addAll(data);
  return http.Response.bytes(utf8.encode(jsonEncode(answer)), 200);
}

Future<FakeServer> startSession({String language = 'en', FakeAuth? auth, FakeSteps? steps, bool start = true}) async {
  SharedPreferences.setMockInitialValues({'locale': language});
  await initializeDateFormatting();
  // No time zone in tests: the app has to work without one.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('flutter_timezone'),
    (_) async => null,
  );
  final server = FakeServer();
  session = Session(auth: auth ?? FakeAuth(), steps: steps ?? FakeSteps(), client: server.client);
  if (start) await session.start();
  return server;
}

/// Real fonts, so text is as wide as on a phone.
Future<void> loadFonts() async {
  final families = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final f in families.cast<Json>()) {
    final loader = FontLoader(f['family'] as String);
    for (final font in (f['fonts'] as List).cast<Json>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}
