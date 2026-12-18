import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../core/session.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  Future<void> _with(Future<void> Function() signIn) async {
    await context.attempt(() async {
      if (registrationConsent != null && !await registrationConsent!(context)) return null;
      await session.authenticate(signIn);
      return null;
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session, builder: (context, _) => _welcome(context));

  Widget _welcome(BuildContext context) {
    final t = context.t;
    if (session.deletionPending) return const _DeletionRecovery();
    final apple = defaultTargetPlatform == TargetPlatform.iOS;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -.42),
            radius: .95,
            colors: [Palette.gold.withValues(alpha: .26), Palette.gold.withValues(alpha: .05), Colors.transparent],
            stops: const [0, .6, 1],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: SegmentedButton<String>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(value: 'en', label: Text('EN'), tooltip: 'English'),
                              ButtonSegment(value: 'es', label: Text('ES'), tooltip: 'Español'),
                            ],
                            selected: {session.languageCode},
                            onSelectionChanged: (s) => session.setLanguage(s.first),
                          ),
                        ),
                      ),
                      const Spacer(),
                      const Padding(padding: EdgeInsets.symmetric(vertical: 32), child: Wordmark(size: 84)),
                      Text(t.welcomeText, style: context.text.bodyLarge, textAlign: TextAlign.center),
                      const Spacer(),
                      if (session.deletionNotice case final notice?) Text(notice, textAlign: TextAlign.center),
                      if (session.signedOutBecause case final reason?)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Text(
                            context.explain(reason),
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Palette.red),
                          ),
                        ),
                      BusyButton(
                        label: t.continueWithGoogle,
                        icon: const Icon(Icons.g_mobiledata, size: 30),
                        onPressed: () => _with(session.auth.google),
                      ),
                      if (apple) ...[
                        gap12,
                        BusyButton(
                          outlined: true,
                          label: t.continueWithApple,
                          icon: const Icon(Icons.apple),
                          onPressed: () => _with(session.auth.apple),
                        ),
                      ],
                      gap12,
                      BusyButton(
                        outlined: true,
                        label: t.continueWithEmail,
                        icon: const Icon(Icons.mail_outline),
                        onPressed: () async => context.go(const EmailScreen(register: true)),
                      ),
                      const _LegalLinks(),
                      gap8,
                      TextButton(onPressed: () => context.go(const EmailScreen(register: false)), child: Text(t.haveAccount)),
                      gap12,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Create an account or sign in with email and password.
class EmailScreen extends StatefulWidget {
  const EmailScreen({super.key, required this.register});

  final bool register;

  @override
  State<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends State<EmailScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  bool _hidden = true;

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _repeat]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await context.attempt(() async {
      if (widget.register && !await _allowRegistration(context)) return null;
      final email = _email.text.trim();
      final password = _password.text;
      await session.authenticate(
        () => widget.register ? session.auth.register(email, password) : session.auth.signIn(email, password),
        name: widget.register ? _name.text.trim() : null,
      );
      return null;
    });
  }

  Future<void> _forgot() async {
    final t = context.t;
    if (!_looksLikeEmail(_email.text)) return context.say(t.enterEmailFirst);
    await context.attempt(() async {
      await session.auth.sendReset(_email.text.trim());
      return t.resetSent;
    });
  }

  static bool _looksLikeEmail(String? s) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s?.trim() ?? '');

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final eye = IconButton(
      tooltip: _hidden ? t.showPassword : t.hidePassword,
      icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined),
      onPressed: () => setState(() => _hidden = !_hidden),
    );
    return Scaffold(
      appBar: AppBar(title: Text(widget.register ? t.createAccount : t.login)),
      body: SafeArea(
        child: Form(
          key: _form,
          child: AutofillGroup(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                if (widget.register) const _LegalLinks(),
                if (widget.register) ...[
                  TextFormField(
                    controller: _name,
                    decoration: InputDecoration(labelText: t.fullName),
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    maxLength: 120,
                    buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                    validator: (v) => v!.trim().isEmpty ? t.required : null,
                  ),
                  gap16,
                ],
                TextFormField(
                  controller: _email,
                  decoration: InputDecoration(labelText: t.email),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.email],
                  validator: (v) => _looksLikeEmail(v) ? null : t.authBadEmail,
                ),
                gap16,
                TextFormField(
                  controller: _password,
                  decoration: InputDecoration(labelText: t.password, suffixIcon: eye, helperText: widget.register ? t.passwordHint : null),
                  obscureText: _hidden,
                  textInputAction: widget.register ? TextInputAction.next : TextInputAction.done,
                  autofillHints: [widget.register ? AutofillHints.newPassword : AutofillHints.password],
                  onFieldSubmitted: widget.register ? null : (_) => _submit(),
                  validator: (v) => v!.isEmpty
                      ? t.required
                      : widget.register && v.length < 8
                      ? t.passwordHint
                      : null,
                ),
                if (widget.register) ...[
                  gap16,
                  TextFormField(
                    controller: _repeat,
                    decoration: InputDecoration(labelText: t.confirmPassword),
                    obscureText: _hidden,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    onFieldSubmitted: (_) => _submit(),
                    validator: (v) => v == _password.text ? null : t.passwordsDiffer,
                  ),
                ] else
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(onPressed: _forgot, child: Text(t.forgotPassword)),
                  ),
                gap24,
                BusyButton(label: widget.register ? t.createAccount : t.login, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Integration points for P1's versioned consent and signed-out legal service.
Future<bool> Function(BuildContext)? registrationConsent;
WidgetBuilder? signedOutLegalLinks;

Future<bool> _allowRegistration(BuildContext context) async {
  final consent = registrationConsent;
  if (consent != null) return consent(context);
  throw ApiException('legal_unavailable', session.languageCode == 'es'
    ? 'El registro no está disponible hasta que se puedan revisar las condiciones.'
    : 'Registration is unavailable until the terms can be reviewed.');
}

class _LegalLinks extends StatelessWidget {
  const _LegalLinks();

  @override
  Widget build(BuildContext context) {
    if (signedOutLegalLinks case final links?) return links(context);
    final t = context.t;
    return Wrap(alignment: WrapAlignment.center, children: [
      for (final title in [t.privacyPolicy, t.terms])
        TextButton(onPressed: () async {
          await context.attempt(() async {
            final config = await session.publicConfig();
            final text = title == t.privacyPolicy ? config.privacy : config.terms;
            if (text == null || text.trim().isEmpty) throw ApiException('legal_unavailable',
              session.languageCode == 'es' ? 'Este documento aún no está disponible.' : 'This document is currently unavailable.');
            if (context.mounted) context.go(Scaffold(appBar: AppBar(title: Text(title)),
              body: SingleChildScrollView(padding: const EdgeInsets.all(20), child: SelectableText(text))));
            return null;
          });
        }, child: Text(title)),
    ]);
  }
}

class _DeletionRecovery extends StatefulWidget {
  const _DeletionRecovery();
  @override
  State<_DeletionRecovery> createState() => _DeletionRecoveryState();
}

class _DeletionRecoveryState extends State<_DeletionRecovery> {
  final _password = TextEditingController();
  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final es = session.languageCode == 'es';
    return Scaffold(body: SafeArea(child: ListView(padding: const EdgeInsets.all(24), children: [
      Text(t.deleteMyAccount, style: context.text.titleLarge),
      Text(session.deletionNotice ?? (es ? 'La eliminación está en curso.' : 'Account deletion is in progress.')),
      if (session.auth.provider == 'password')
        TextField(controller: _password, obscureText: true, decoration: InputDecoration(labelText: t.password)),
      BusyButton(label: es ? 'Reintentar la eliminación' : 'Retry deletion', onPressed: () async {
        await context.attempt(() async {
          await session.deleteAccount(password: _password.text);
          return null;
        });
      }),
      TextButton(onPressed: session.signOut, child: Text(t.logout)),
    ])));
  }
}
