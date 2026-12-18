/// The Laravel backend. Override for testing: flutter run --dart-define=API=http://10.0.2.2:8000/api/v1
const apiBase = String.fromEnvironment('API', defaultValue: 'https://revon.fit/api/v1');

/// Only needed when Google sign-in on Android reports a missing client id:
/// Firebase console > Authentication > Sign-in method > Google > Web SDK configuration > Web client ID.
const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

Uri privacyPolicyUrl(String languageCode) =>
    Uri.parse(languageCode == 'es' ? 'https://revon.fit/privacy?lang=es' : 'https://revon.fit/privacy');
