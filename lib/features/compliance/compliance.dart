// Transport-neutral until the backend owner approves the P0 wire contract.
enum ConsentPurpose { terms, communityRules, healthSync, thirdPartyAi }

enum ConsentDecision { accepted, declined, withdrawn }

typedef AccountScope = ({String uid, int generation});

class Disclosure {
  const Disclosure({required this.version, required this.locale, required this.notice, required this.url});
  final String version, locale, notice;
  final Uri url;

  bool usableFor(String language) => locale == language && version.trim().isNotEmpty && notice.trim().isNotEmpty && isLegalUrl(url);
}

bool isLegalUrl(Uri? uri) => uri != null && uri.scheme == 'https' && uri.host.isNotEmpty && uri.userInfo.isEmpty;

class LegalResources {
  const LegalResources({
    this.privacy,
    this.terms,
    this.communityRules,
    this.support,
    this.deleteAccount,
    this.disclosures = const {},
  });
  final Uri? privacy, terms, communityRules, support, deleteAccount;
  final Map<ConsentPurpose, Disclosure> disclosures;
}

// Implementations may supply only owner-reviewed content and destinations.
abstract interface class LegalService {
  Future<LegalResources> current(String locale);
}

typedef ConsentRecord = ({ConsentPurpose purpose, String version, ConsentDecision state, int revision});

// Bind transport credentials to this exact session, including after async token refresh.
abstract interface class ConsentService {
  AccountScope get scope;
  bool get isCurrent;
  Future<ConsentRecord?> read(ConsentPurpose purpose);
  Future<ConsentRecord> setDecision(
    ConsentPurpose purpose,
    String version,
    ConsentDecision state, {
    required String locale,
    required int? expectedRevision,
  });
}

typedef Decide = Future<ConsentDecision?> Function(Disclosure disclosure);

/// Never persist or infer a grant. The protected server operation must recheck
/// age, account, purpose and current version atomically at use time.
Future<bool> decideConsent(LegalService legal, ConsentService service, String locale, ConsentPurpose purpose, Decide prompt) async {
  if (!service.isCurrent) return false;
  final disclosure = (await legal.current(locale)).disclosures[purpose];
  if (disclosure == null || !disclosure.usableFor(locale) || !service.isCurrent) return false;
  final record = await service.read(purpose);
  if (!service.isCurrent) return false;
  if (record != null) {
    if (record.purpose != purpose || record.revision < 0 || record.version.trim().isEmpty) return false;
    if (record.version == disclosure.version && record.state == ConsentDecision.accepted) return true;
  }
  final decision = await prompt(disclosure);
  if (!service.isCurrent || decision == null) return false;
  final result = await service.setDecision(purpose, disclosure.version, decision, locale: locale, expectedRevision: record?.revision);
  return service.isCurrent &&
      decision == ConsentDecision.accepted &&
      result.state == decision &&
      result.purpose == purpose &&
      result.version == disclosure.version &&
      result.revision >= 0 &&
      (record == null || result.revision > record.revision);
}

/// Call after stopping local processing and queued work. A failed acknowledgement
/// requires retry; never resume automatically. Withdrawal needs no active legal URL.
Future<bool> withdrawConsent(ConsentService service, String locale, ConsentPurpose purpose) async {
  if (purpose != ConsentPurpose.healthSync && purpose != ConsentPurpose.thirdPartyAi) return false;
  if (!service.isCurrent) return false;
  final record = await service.read(purpose);
  if (!service.isCurrent) return false;
  if (record == null) return true;
  if (record.purpose != purpose || record.revision < 0 || record.version.trim().isEmpty) return false;
  if (record.state != ConsentDecision.accepted) return true;
  final result = await service.setDecision(
    purpose,
    record.version,
    ConsentDecision.withdrawn,
    locale: locale,
    expectedRevision: record.revision,
  );
  return service.isCurrent &&
      result.purpose == purpose &&
      result.state == ConsentDecision.withdrawn &&
      result.version == record.version &&
      result.revision > record.revision;
}

/// Calendar dates in the policy jurisdiction. Feb 29 anniversaries fall on
/// March 1 in common years; use only where that rule has been approved.
bool meetsMinimumAge({required DateTime birth, required DateTime today, required int? minimumYears}) {
  if (minimumYears == null || minimumYears < 0 || birth.year < 1) return false;
  final anniversary = DateTime.utc(birth.year + minimumYears, birth.month, birth.day);
  return !DateTime.utc(today.year, today.month, today.day).isBefore(anniversary);
}

/// For the approved optional onboarding contract only. An omitted measurement
/// or preference must never be replaced with a default on the server.
Map<String, Object> optionalProfileFields({
  String? gender,
  double? heightCm,
  double? weightKg,
  double? targetWeightKg,
  int? goalId,
  String? activityLevel,
  String? workoutExperience,
  Set<int>? preferredDays,
}) => {
  'gender': ?gender,
  'height_cm': ?heightCm,
  'weight_kg': ?weightKg,
  'target_weight_kg': ?targetWeightKg,
  'fitness_goal_id': ?goalId,
  'activity_level': ?activityLevel,
  'workout_experience': ?workoutExperience,
  if (preferredDays != null && preferredDays.isNotEmpty) 'preferred_workout_days': preferredDays.toList()..sort(),
};
