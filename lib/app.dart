// The bridge is needed until every package has moved to material_ui.
// ignore_for_file: deprecated_member_use
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'core/push.dart';
import 'config.dart';
import 'core/session.dart';
import 'core/theme.dart';
import 'features/compliance/compliance.dart';
import 'features/compliance/legal_ui.dart';
import 'l10n/app_localizations.dart';
import 'screens/auth.dart';
import 'screens/onboarding.dart';
import 'screens/shell.dart';
import 'widgets/common.dart';

final navigatorKey = GlobalKey<NavigatorState>();
final messengerKey = GlobalKey<ScaffoldMessengerState>();

class RevonApp extends StatelessWidget {
  const RevonApp({super.key, this.missingFirebase = false, this.firebaseInitializationFailed = false, this.home});

  final bool missingFirebase;
  final bool firebaseInitializationFailed;

  /// Shows one screen on its own, for tests.
  final Widget? home;

  @override
  Widget build(BuildContext context) {
    if (missingFirebase || firebaseInitializationFailed)
      return _app(null, _MissingFirebase(initializationFailed: firebaseInitializationFailed));
    return ListenableBuilder(listenable: session, builder: (_, _) => _app(session.locale, home ?? const _Root()));
  }

  Widget _app(Locale? locale, Widget home) => MaterialApp(
    title: 'Revon Fit AI',
    debugShowCheckedModeBanner: false,
    navigatorKey: navigatorKey,
    scaffoldMessengerKey: messengerKey,
    theme: revonTheme(),
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
    builder: (_, child) => AnnotatedRegion(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent, systemNavigationBarColor: Palette.ink),
      child: MaterialUiCompatibilityBridge(child: child!),
    ),
    home: home,
  );
}

/// Picks the first screen from the sign-in state.
class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  Stage? _last;

  @override
  void initState() {
    super.initState();
    session.addListener(_changed);
  }

  @override
  void dispose() {
    session.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (_last == session.stage) return;
    setState(() => _last = session.stage);
    // Sign-in, sign-out and onboarding start from a clean stack of screens.
    navigatorKey.currentState?.popUntil((route) => route.isFirst);
    if (session.stage == Stage.ready && !kIsWeb) Push.start();
  }

  @override
  Widget build(BuildContext context) => switch (session.stage) {
    Stage.starting => const Scaffold(body: Center(child: Wordmark(size: 44))),
    Stage.signedOut => const WelcomeScreen(),
    Stage.onboarding => const OnboardingScreen(),
    Stage.failed => Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ErrorView(error: session.error!, retry: session.start),
            ),
            TextButton(onPressed: session.signOut, child: Text(context.t.logout)),
            LegalLinks(fallback: publicLegalResources(context)),
            gap16,
          ],
        ),
      ),
    ),
    Stage.ready => const Shell(),
  };
}

class _MissingFirebase extends StatelessWidget {
  const _MissingFirebase({this.initializationFailed = false});

  final bool initializationFailed;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Wordmark(size: 44),
            const SizedBox(height: 32),
            Text(
              initializationFailed
                  ? (Localizations.localeOf(context).languageCode == 'es' ? 'No se pudo iniciar la aplicación' : 'App could not start')
                  : context.t.firebaseMissingTitle,
              style: context.text.titleLarge,
              textAlign: TextAlign.center,
            ),
            gap12,
            Text(
              initializationFailed
                  ? (Localizations.localeOf(context).languageCode == 'es'
                        ? 'Comprueba tu conexión y vuelve a abrir la aplicación.'
                        : 'Check your connection and reopen the app.')
                  : context.t.firebaseMissingText,
              textAlign: TextAlign.center,
              style: muted(context),
            ),
            LegalLinks(fallback: publicLegalResources(context)),
          ],
        ),
      ),
    ),
  );
}

// Public destinations supplied by the publisher. The live content and support
// route still need independent release verification.
LegalResources publicLegalResources(BuildContext context) {
  final language = Localizations.localeOf(context).languageCode;
  return LegalResources(
    privacy: privacyPolicyUrl(language),
    terms: termsOfUseUrl(language),
    communityRules: communityRulesUrl(language),
    support: supportUrl(language),
    deleteAccount: deleteAccountUrl(language),
  );
}
