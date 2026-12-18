import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'compliance.dart';

// Identifiers are the proposed P10 ARB keys.
enum LegalCopy {
  legalPrivacy('Privacy policy', 'Política de privacidad'),
  legalTerms('Terms of use', 'Condiciones de uso'),
  legalCommunity('Community rules', 'Normas de la comunidad'),
  legalSupport('Contact support', 'Contactar con soporte'),
  legalDelete('Delete account information', 'Información para eliminar la cuenta'),
  legalHealth('Step synchronization', 'Sincronización de pasos'),
  legalAi('Third-party AI', 'IA de terceros'),
  legalReview('Read the full document', 'Leer el documento completo'),
  legalAccept('Accept', 'Aceptar'),
  consentDecline('Decline', 'Rechazar'),
  legalBirthDate('Date of birth', 'Fecha de nacimiento'),
  legalUnavailable('Currently unavailable. Please try again later.', 'No disponible. Inténtalo de nuevo más tarde.');

  const LegalCopy(this.en, this.es);
  final String en, es;
  String label(BuildContext context) => Localizations.localeOf(context).languageCode == 'es' ? es : en;
}

const _titles = {
  ConsentPurpose.terms: LegalCopy.legalTerms,
  ConsentPurpose.communityRules: LegalCopy.legalCommunity,
  ConsentPurpose.healthSync: LegalCopy.legalHealth,
  ConsentPurpose.thirdPartyAi: LegalCopy.legalAi,
};

void _unavailable(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(LegalCopy.legalUnavailable.label(context))));
}

Future<void> _open(BuildContext context, Uri? uri) async {
  try {
    if (uri != null && await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  } on Exception {
    // Includes platform launch failures.
  }
  if (context.mounted) _unavailable(context);
}

bool _usable(Uri? uri, bool support) =>
    isLegalUrl(uri) ||
    (support &&
        uri != null &&
        uri.scheme == 'mailto' &&
        !uri.hasAuthority &&
        !uri.hasQuery &&
        !uri.hasFragment &&
        RegExp(r'^[A-Za-z0-9._+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$').hasMatch(uri.path));

/// Supply only resources verified for the current locale. Render immediately
/// with empty resources on config failure; refresh via the parent route.
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key, this.current = const LegalResources(), this.fallback = const LegalResources()});
  final LegalResources current, fallback;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    Uri? target(LegalResources resources, LegalCopy kind) {
      if (kind == LegalCopy.legalPrivacy) return resources.privacy;
      if (kind == LegalCopy.legalSupport) return resources.support;
      if (kind == LegalCopy.legalDelete) return resources.deleteAccount;
      final purpose = kind == LegalCopy.legalTerms ? ConsentPurpose.terms : ConsentPurpose.communityRules;
      final doc = resources.disclosures[purpose];
      if (doc != null && doc.usableFor(locale)) return doc.url;
      return kind == LegalCopy.legalTerms ? resources.terms : resources.communityRules;
    }

    return Column(
      children: [
        for (final kind in [
          LegalCopy.legalPrivacy,
          LegalCopy.legalTerms,
          LegalCopy.legalCommunity,
          LegalCopy.legalSupport,
          LegalCopy.legalDelete,
        ])
          Builder(
            builder: (context) {
              final support = kind == LegalCopy.legalSupport;
              final primary = target(current, kind);
              final candidate = _usable(primary, support) ? primary : target(fallback, kind);
              final available = _usable(candidate, support);
              return ListTile(
                title: Text(kind.label(context)),
                subtitle: available ? null : Text(LegalCopy.legalUnavailable.label(context)),
                enabled: available,
                onTap: available ? () => _open(context, candidate) : null,
              );
            },
          ),
      ],
    );
  }
}

Future<bool> ensureConsent(
  BuildContext context,
  ConsentPurpose purpose, {
  required LegalService legal,
  required ConsentService service,
}) async {
  final locale = Localizations.localeOf(context).languageCode;
  bool active() => context.mounted && service.isCurrent && Localizations.localeOf(context).languageCode == locale;
  var accepted = false;
  var prompted = false;
  try {
    final allowed = await decideConsent(legal, service, locale, purpose, (doc) async {
      if (!active()) return null;
      prompted = true;
      final decision = await showDialog<ConsentDecision>(
        context: context,
        builder: (dialog) => AlertDialog(
          scrollable: true,
          title: Text(_titles[purpose]!.label(dialog)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(doc.notice),
              TextButton(onPressed: () => _open(dialog, doc.url), child: Text(LegalCopy.legalReview.label(dialog))),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, ConsentDecision.declined),
              child: Text(LegalCopy.consentDecline.label(dialog)),
            ),
            TextButton(onPressed: () => Navigator.pop(dialog, ConsentDecision.accepted), child: Text(LegalCopy.legalAccept.label(dialog))),
          ],
        ),
      );
      accepted = decision == ConsentDecision.accepted;
      return active() ? decision : null;
    });
    if (!allowed && (!prompted || accepted) && context.mounted && active()) _unavailable(context);
    return allowed && active();
  } on Exception {
    if (context.mounted && active()) _unavailable(context);
    return false;
  }
}

Future<bool> ensureCommunityConsent(BuildContext context, {required LegalService legal, required ConsentService service}) async {
  for (final purpose in [ConsentPurpose.terms, ConsentPurpose.communityRules]) {
    if (!context.mounted || !service.isCurrent || !await ensureConsent(context, purpose, legal: legal, service: service)) return false;
  }
  return service.isCurrent;
}

/// No qualifying birthday is preselected. The caller supplies the civil date
/// for the approved jurisdiction and validates eligibility after selection.
Future<DateTime?> askBirthDate(BuildContext context, {required DateTime today}) => showDatePicker(
  context: context,
  firstDate: DateTime(1),
  lastDate: today,
  currentDate: today,
  initialEntryMode: DatePickerEntryMode.input,
  helpText: LegalCopy.legalBirthDate.label(context),
);
