import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/models.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../config.dart';
import '../features/compliance/legal_ui.dart';
import '../widgets/common.dart';
import 'home.dart' show VerifyEmailCard;

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _openPage(BuildContext context, Uri? url) async {
    try {
      if (url != null && await launchUrl(url, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (context.mounted) context.say(context.t.cannotOpenLink);
  }

  Future<void> _language(BuildContext context, String code) => context.attempt(() async {
    await session.setLanguage(code);
    return null;
  });

  Future<void> _delete(BuildContext context) async {
    final t = context.t;
    if (!await context.confirm(t.deleteAccountAsk, text: t.deleteAccountText, yes: t.continueLabel) || !context.mounted) return;
    String? password;
    if (session.auth.provider == 'password') {
      password = await showDialog<String>(context: context, builder: (_) => const _PasswordDialog());
      if (password == null || !context.mounted) return;
    }
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    ).ignore();
    final deleted = await context.attempt(() async {
      await session.deleteAccount(password: password);
      return t.accountDeleted;
    });
    // After success the first screen has already taken over.
    if (!deleted && context.mounted) Navigator.of(context, rootNavigator: true).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.settings)),
      body: ListView(
        padding: pagePadding,
        children: [
          const VerifyEmailCard(),
          SectionTitle(t.language),
          ListenableBuilder(
            listenable: session,
            builder: (context, _) => Column(
              spacing: 8,
              children: [
                for (final (code, name) in const [('en', 'English'), ('es', 'Español')])
                  ChoiceTile(title: name, selected: session.languageCode == code, onTap: () => _language(context, code)),
              ],
            ),
          ),
          SectionTitle(t.privacyTitle),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: const Icon(Icons.privacy_tip_outlined, color: Palette.gold),
            title: Text(t.privacyPolicy),
            onTap: () => _openPage(context, privacyPolicyUrl(session.languageCode)),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: const Icon(Icons.directions_walk, color: Palette.gold),
            title: Text(session.languageCode == 'es' ? 'Desconectar sincronización de pasos' : 'Disconnect step sync'),
            onTap: () => context.attempt(() async {
              await session.steps.disconnect();
              session.changed();
              return session.languageCode == 'es'
                  ? 'Se detuvieron futuras sincronizaciones. Revoca el acceso del dispositivo en Apple Health o Health Connect. Solicita aparte la eliminación de los pasos guardados.'
                  : 'Future sync stopped. Revoke device access in Apple Health or Health Connect. Request deletion of stored steps separately.';
            }),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: const Icon(Icons.block, color: Palette.gold),
            title: Text(t.blockedPeople),
            trailing: const Icon(Icons.chevron_right, color: Palette.muted),
            onTap: () => context.go(const BlockedScreen()),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: const Icon(Icons.delete_outline, color: Palette.red),
            title: Text(t.deleteMyAccount, style: const TextStyle(color: Palette.red)),
            onTap: () => _delete(context),
          ),
        ],
      ),
    );
  }
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog();

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return AlertDialog(
      title: Text(t.confirmWithPassword),
      content: TextField(
        controller: _text,
        autofocus: true,
        obscureText: true,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(labelText: t.password),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Palette.red),
          onPressed: _text.text.isEmpty ? null : () => Navigator.pop(context, _text.text),
          child: Text(t.deleteMyAccount),
        ),
      ],
    );
  }
}

class BlockedScreen extends StatelessWidget {
  const BlockedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.blockedPeople)),
      body: LoadView(
        load: () async => [for (final j in (await session.api.get('blocked-users')).list) Author(j)],
        builder: (context, people, reload) => ListView(
          padding: pagePadding,
          children: [
            if (people.isEmpty) EmptyView(icon: Icons.block, title: t.nobodyBlocked),
            for (final p in people)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Avatar(p.photoUrl),
                title: Text(p.name),
                trailing: TextButton(
                  onPressed: () async {
                    final done = await context.attempt(() async => (await session.api.delete('users/${p.id}/block')).message);
                    if (done) session.changed();
                  },
                  child: Text(t.unblock),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final language = session.languageCode;
    Widget page(BuildContext context, String title, String text) => Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [SelectableText(text, style: context.text.bodyLarge)],
      ),
    );
    Widget webLink(String title, Uri url) => ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      trailing: const Icon(Icons.chevron_right, color: Palette.muted),
      onTap: () async {
        try {
          if (await launchUrl(url, mode: LaunchMode.externalApplication)) return;
        } catch (_) {}
        if (context.mounted) context.say(t.cannotOpenLink);
      },
    );
    return Scaffold(
      appBar: AppBar(title: Text(t.aboutApp)),
      body: LoadView<AppConfig>(
        load: session.config,
        builder: (context, config, _) => ListView(
          padding: pagePadding,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: config.logoUrl == null
                    ? const Wordmark()
                    : SizedBox(height: 140, child: Image.network(config.logoUrl!, errorBuilder: (_, _, _) => const Wordmark())),
              ),
            ),
            Text(config.about ?? t.aboutDefault, style: context.text.bodyLarge),
            gap16,
            for (final (title, text, url) in [
              (t.terms, config.terms, termsOfUseUrl(language)),
              (t.privacyPolicy, config.privacy, privacyPolicyUrl(language)),
            ])
              if (text != null && text.trim().isNotEmpty)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(title),
                  trailing: const Icon(Icons.chevron_right, color: Palette.muted),
                  onTap: () => context.go(Builder(builder: (c) => page(c, title, text))),
                )
              else
                webLink(title, url),
            webLink(LegalCopy.legalCommunity.label(context), communityRulesUrl(language)),
            if (config.supportEmail != null && config.supportEmail!.trim().isNotEmpty)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(t.contactSupport),
                subtitle: Text(config.supportEmail!),
                trailing: const Icon(Icons.mail_outline, color: Palette.muted),
                onTap: () async {
                  final opened = await launchUrl(Uri(scheme: 'mailto', path: config.supportEmail));
                  if (!opened && context.mounted) context.say(t.cannotOpenLink);
                },
              ),
            if (config.supportEmail == null || config.supportEmail!.trim().isEmpty)
              webLink(t.contactSupport, supportUrl(language)),
            webLink(LegalCopy.legalDelete.label(context), deleteAccountUrl(language)),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t.licenses),
              onTap: () => showLicensePage(context: context, applicationName: config.appName),
            ),
          ],
        ),
      ),
    );
  }
}
