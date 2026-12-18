import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:revon_fit/core/api.dart';
import 'package:revon_fit/core/format.dart';
import 'package:revon_fit/widgets/common.dart';

void main() {
  Api api(String body, {void Function(http.Request)? inspect}) => Api(
    token: ({refresh = false}) async => 'test-token',
    language: () => 'en',
    client: MockClient((request) async {
      inspect?.call(request);
      return http.Response(body, 200);
    }),
  );

  test('malformed collection and pagination fail safely', () async {
    final result = await api('{"success":true,"data":[{"id":1},null],"meta":{"pagination":{"last_page":"many"}}}').get('diets');
    expect(result.lastPage, 1);
    expect(() => result.list, throwsA(isA<ApiException>().having((e) => e.code, 'code', 'invalid_response')));
    final map = await api('{"success":true,"data":[]}').get('diets/1');
    expect(() => map.map, throwsA(isA<ApiException>().having((e) => e.code, 'code', 'invalid_response')));
  });

  test('validation fields and malformed server errors do not throw casts', () async {
    expect(const ApiException('validation_failed', '', {'weight': []}).field('weight'), isNull);
    expect(const ApiException('validation_failed', '', {'weight': 'Invalid'}).field('weight'), 'Invalid');
    final result = api('{"success":false,"code":12,"message":{},"errors":{"weight":[]}}').get('metrics');
    await expectLater(result, throwsA(isA<ApiException>().having((e) => e.code, 'code', 'server_error')));
  });

  test('API accepts relative service paths and rejects unsafe destinations', () async {
    Uri? sent;
    await api('{"success":true,"data":null}', inspect: (r) => sent = r.url).get('metrics', {'days': 30});
    expect(sent?.scheme, 'https');
    expect(sent?.path, '/api/v1/metrics');
    expect(sent?.queryParameters['days'], '30');
    for (final path in ['https://other.example/path', '../profile', '/profile', 'profile?token=secret']) {
      await expectLater(api('').get(path), throwsA(isA<ApiException>().having((e) => e.code, 'code', 'invalid_request')));
    }
  });

  test('media and local time inputs are validated', () {
    expect(safeMediaUri('http://example.com/image.png'), isNull);
    expect(safeMediaUri('https://user:pass@example.com/image.png'), isNull);
    expect(safeMediaUri('https://example.com/image.png')?.host, 'example.com');
    expect(tryParseTime('23:59')?.hour, 23);
    expect(tryParseTime('24:00'), isNull);
    expect(tryParseTime('9:00'), isNull);
  });
}
