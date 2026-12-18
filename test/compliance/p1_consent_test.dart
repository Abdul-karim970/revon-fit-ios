import 'package:flutter_test/flutter_test.dart';
import 'package:revon_fit/features/compliance/compliance.dart';

class _Legal implements LegalService {
  String version = '2';
  @override
  Future<LegalResources> current(String locale) async => LegalResources(
    disclosures: {
      for (final p in ConsentPurpose.values)
        p: Disclosure(version: version, locale: 'en', notice: 'Test disclosure', url: Uri.https('example.test', '/rules')),
    },
  );
}

class _Account implements ConsentService {
  @override
  final scope = (uid: 'synthetic', generation: 1);
  @override
  bool isCurrent = true;
  final records = <ConsentPurpose, ConsentRecord>{};

  @override
  Future<ConsentRecord?> read(ConsentPurpose purpose) async => records[purpose];
  @override
  Future<ConsentRecord> setDecision(
    ConsentPurpose purpose,
    String version,
    ConsentDecision state, {
    required String locale,
    required int? expectedRevision,
  }) async {
    if (!isCurrent || records[purpose]?.revision != expectedRevision) throw Exception('Conflict');
    return records[purpose] = (purpose: purpose, version: version, state: state, revision: (expectedRevision ?? 0) + 1);
  }
}

void main() {
  test('fresh server record, purpose isolation, version change and withdrawal', () async {
    final legal = _Legal();
    final account = _Account();
    const purpose = ConsentPurpose.healthSync;
    var prompts = 0;
    Future<ConsentDecision> accept(Disclosure doc) async {
      prompts++;
      return ConsentDecision.accepted;
    }

    Future<bool> request() => decideConsent(legal, account, 'en', purpose, accept);
    expect(await request(), isTrue);
    expect(await request(), isTrue);
    expect(prompts, 1);
    expect(await account.read(ConsentPurpose.thirdPartyAi), isNull);
    legal.version = '3';
    expect(await request(), isTrue);
    expect(prompts, 2);
    expect(await withdrawConsent(account, 'en', purpose), isTrue);
    expect((await account.read(purpose))?.state, ConsentDecision.withdrawn);
    expect(await decideConsent(legal, account, 'en', purpose, (_) async => ConsentDecision.declined), isFalse);
  });

  test('wrong language, dismissal and session switch cannot grant', () async {
    final legal = _Legal();
    final account = _Account();
    const purpose = ConsentPurpose.terms;
    expect(await decideConsent(legal, account, 'es', purpose, (_) => fail('unexpected prompt')), isFalse);
    expect(await decideConsent(legal, account, 'en', purpose, (_) async => null), isFalse);
    expect(
      await decideConsent(legal, account, 'en', purpose, (_) async {
        account.isCurrent = false;
        return ConsentDecision.accepted;
      }),
      isFalse,
    );
    expect(account.records, isEmpty);
  });

  test('age uses calendar boundaries and requires an approved minimum', () {
    final birth = DateTime.utc(2008, 2, 29);
    bool eligible(DateTime today, int? years) => meetsMinimumAge(birth: birth, today: today, minimumYears: years);
    expect(eligible(DateTime.utc(2026, 2, 28), 18), isFalse);
    expect(eligible(DateTime.utc(2026, 3, 1), 18), isTrue);
    expect(eligible(DateTime.utc(2026, 3, 1), null), isFalse);
  });
}
