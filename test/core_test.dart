import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:revon_fit/core/api.dart';

void main() {
  Api api(MockClientHandler handler) =>
      Api(token: ({refresh = false}) async => refresh ? 'fresh' : 'old', language: () => 'en', client: MockClient(handler));

  test('an expired token is renewed once', () async {
    final used = <String?>[];
    final result = await api((r) async {
      used.add(r.headers['Authorization']);
      return used.length == 1
          ? http.Response('{"success":false,"code":"token_expired","message":"x","errors":null}', 401)
          : http.Response('{"success":true,"message":"OK","data":[]}', 200);
    }).get('posts');
    expect(used, ['Bearer old', 'Bearer fresh']);
    expect(result.list, isEmpty);
  });

  test('a web page instead of JSON is reported as blocked', () {
    expect(
      api((_) async => http.Response('<html>One moment</html>', 200)).get('home'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'blocked')),
    );
  });

  test('no connection is reported as offline', () {
    expect(
      api((_) async => throw const SocketException('down')).get('home'),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'offline')),
    );
  });

  test('a disabled account ends the session', () async {
    ApiException? told;
    final a = api((_) async => http.Response('{"success":false,"code":"account_disabled","message":"Disabled","errors":null}', 403))
      ..onRejected = (e) => told = e;
    await expectLater(a.get('home'), throwsA(isA<ApiException>()));
    expect(told?.message, 'Disabled');
  });

  test('Spanish is complete, uses the agreed words and has no English left over', () {
    Json read(String code) => jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync()) as Json;
    final en = read('en')..removeWhere((k, _) => k.startsWith('@'));
    final es = read('es')..removeWhere((k, _) => k.startsWith('@'));
    expect(es.keys.toSet(), en.keys.toSet());
    final same = {
      for (final k in en.keys)
        if (en[k] == es[k]) k,
    };
    expect(same, {'minutes', 'seconds', 'ml', 'kcal', 'setsReps', 'blogs'});
    const agreed = {
      'tabHome': 'Inicio', 'tabDiet': 'Dieta', 'tabShop': 'Tienda', 'tabCommunity': 'Comunidad', //
      'tabSchedule': 'Calendario', 'tabProfile': 'Perfil', 'dailyProgress': 'Progreso del seguimiento diario',
      'bodyParts': 'Ejercicios por grupo muscular', 'workoutHistory': 'Historial de entrenamientos',
      'exerciseHistory': 'Historial de ejercicios', 'settings': 'Configuración',
      'dailyReminders': 'Recordatorios diarios', 'search': 'Buscar', 'continueLabel': 'Continuar',
      'waterIntake': 'Consumo de agua', 'stepsCount': 'Recuento de pasos',
    };
    for (final e in agreed.entries) {
      expect(es[e.key], e.value);
    }
  });
}
