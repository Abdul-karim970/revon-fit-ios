/// The Laravel backend. Override for testing: flutter run --dart-define=API=http://10.0.2.2:8000/api/v1
const apiBase = String.fromEnvironment('API', defaultValue: 'https://revon.fit/api/v1');

/// Only needed when Google sign-in on Android reports a missing client id:
/// Firebase console > Authentication > Sign-in method > Google > Web SDK configuration > Web client ID.
const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

Uri _publicPage(String path, String languageCode) =>
    Uri.https('revon.fit', path, {'lang': languageCode == 'es' ? 'es' : 'en'});

Uri termsOfUseUrl(String languageCode) => _publicPage('/terms', languageCode);
Uri communityRulesUrl(String languageCode) => _publicPage('/community-rules', languageCode);
Uri supportUrl(String languageCode) => _publicPage('/support', languageCode);
Uri privacyPolicyUrl(String languageCode) => _publicPage('/privacy', languageCode);
Uri deleteAccountUrl(String languageCode) => _publicPage('/delete-account', languageCode);
