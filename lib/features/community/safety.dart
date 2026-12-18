import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config.dart';
import '../../core/session.dart';
import '../compliance/local_agreement.dart';
import '../../widgets/common.dart';

enum ReportKind { post, comment, user }

extension CommunityCopy on BuildContext {
  String communityText(String en, String es) => Localizations.localeOf(this).languageCode == 'es' ? es : en;

  String reportTitle(ReportKind kind) => switch (kind) {
    ReportKind.post => communityText('Report post', 'Denunciar publicación'),
    ReportKind.comment => communityText('Report comment', 'Denunciar comentario'),
    ReportKind.user => communityText('Report user', 'Denunciar usuario'),
  };

  String get rulesTitle => communityText('Community rules and support', 'Normas de la comunidad y ayuda');
  String get rulesSummary => communityText(
    'Posts, comments, public names and photos must respect others. Abuse, hate, harassment, threats, bullying, sexual or exploitative material, child exploitation, illegal content and infringement of others’ rights are prohibited.',
    'Respeta a los demás en las publicaciones, comentarios, nombres públicos y fotos. Se prohíben el abuso, el odio, el acoso, las amenazas, la intimidación, el contenido sexual o de explotación, la explotación infantil, el contenido ilegal y las infracciones de derechos ajenos.',
  );
}

/// P10 supplies these adapters only once P1 and the backend contracts are approved.
class CommunityActions extends ChangeNotifier {
  CommunityActions._(this.owner) : account = owner.user?.id {
    owner.addListener(_accountChanged);
    owner.revision.addListener(_refreshRecentBlocks);
  }

  static final _instances = Expando<CommunityActions>();
  static CommunityActions get current => _instances[session] ??= CommunityActions._(session);
  static Future<bool> Function(BuildContext, String purpose)? ensureConsent;

  final Session owner;
  int? account;
  int epoch = 0;
  int _blockRevision = 0;
  final _blocked = <int>{};
  final _reports = <(ReportKind, int, String)>{};

  bool active(int generation) => owner == session && account != null && generation == epoch && owner.stage == Stage.ready;
  bool hides(int id) => _blocked.contains(id);

  void _accountChanged() {
    if (account == owner.user?.id) return;
    account = owner.user?.id;
    epoch++;
    _blocked.clear();
    _reports.clear();
    notifyListeners();
  }

  Future<bool> allowPublication(BuildContext context) async {
    final gate = ensureConsent;
    final generation = epoch;
    if (!active(generation)) return false;
    try {
      if (gate == null) {
        final uid = owner.uid;
        if (uid == null) return false;
        if (!await LocalAgreement.accepted(uid)) {
          if (!context.mounted || !active(generation) || !await _askRules(context)) return false;
          if (!active(generation) || owner.uid != uid) return false;
          await LocalAgreement.save(uid);
        }
        return context.mounted && active(generation);
      }
      for (final purpose in ['terms', 'community_rules']) {
        if (!context.mounted || !active(generation) || !await gate(context, purpose)) return false;
      }
      return context.mounted && active(generation);
    } catch (error) {
      if (context.mounted && active(generation)) context.say(context.explain(error));
      return false;
    }
  }

  Future<bool> _askRules(BuildContext context) async {
    final es = Localizations.localeOf(context).languageCode == 'es';
    var checked = false;
    return await showDialog<bool>(
          context: context,
          builder: (dialog) => StatefulBuilder(
            builder: (dialog, update) => AlertDialog(
              scrollable: true,
              title: Text(es ? 'Antes de publicar' : 'Before you post'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(es ? 'Lee y acepta las condiciones y las normas de la comunidad.' : 'Read and agree to the terms and community rules.'),
                  Wrap(
                    children: [
                      TextButton(
                        onPressed: () => launchUrl(termsOfUseUrl(owner.languageCode), mode: LaunchMode.externalApplication),
                        child: Text(es ? 'Condiciones de uso' : 'Terms of Use'),
                      ),
                      TextButton(
                        onPressed: () => launchUrl(communityRulesUrl(owner.languageCode), mode: LaunchMode.externalApplication),
                        child: Text(es ? 'Normas de la comunidad' : 'Community Rules'),
                      ),
                    ],
                  ),
                  CheckboxListTile(
                    value: checked,
                    onChanged: (value) => update(() => checked = value ?? false),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(es ? 'Acepto las condiciones y las normas.' : 'I agree to the terms and rules.'),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(es ? 'Ahora no' : 'Not now')),
                TextButton(onPressed: checked ? () => Navigator.pop(dialog, true) : null, child: Text(es ? 'Continuar' : 'Continue')),
              ],
            ),
          ),
        ) ??
        false;
  }

  Future<Map<String, String>> reasons(bool spanish) async {
    try {
      final options = (await owner.config()).options('report_reasons');
      final result = <String, String>{};
      for (final option in options) {
        final value = option.value;
        if (value is String && value.trim().isNotEmpty && option.label.trim().isNotEmpty) result[value] = option.label;
      }
      if (result.isNotEmpty) return result;
    } catch (_) {
      // The same five wire values appear in both recorded config responses.
    }
    return {
      'spam': spanish ? 'Correo no deseado' : 'Spam',
      'harassment': spanish ? 'Acoso' : 'Harassment',
      'inappropriate': spanish ? 'Contenido inapropiado' : 'Inappropriate content',
      'misinformation': spanish ? 'Información falsa' : 'False information',
      'other': spanish ? 'Otro motivo' : 'Other reason',
    };
  }

  Future<void> report(BuildContext context, ReportKind kind, int id, String reason, {ReportKind? via}) async {
    final generation = epoch;
    if (!active(generation)) return;
    final key = (kind, id, reason);
    if (!_reports.add(key)) {
      context.say(
        context.communityText('This report is already pending or submitted.', 'Esta denuncia ya está pendiente o se ha enviado.'),
      );
      return;
    }
    try {
      final collection = switch (kind == ReportKind.user ? via : kind) {
        ReportKind.post => 'posts',
        ReportKind.comment => 'comments',
        _ => throw StateError('A post or comment is required for this report'),
      };
      final message = (await owner.api.post('$collection/$id/report', {'reason': reason})).message;
      if (context.mounted && active(generation)) {
        context.say(message != null && message.isNotEmpty ? message : context.communityText('Report sent.', 'Denuncia enviada.'));
      }
    } catch (error) {
      if (!active(generation)) return;
      _reports.remove(key);
      if (context.mounted) context.say(context.explain(error));
    }
  }

  Future<void> block(int id) async {
    final generation = epoch;
    await owner.api.put('users/$id/block');
    if (!active(generation)) return;
    _blocked.add(id);
    _blockRevision = owner.revision.value + 1;
    notifyListeners();
    owner.changed();
  }

  // Settings already increments revision after a successful unblock. Reconcile
  // only locally suppressed IDs. Failed reads retain the last confirmed block.
  Future<void> _refreshRecentBlocks() async {
    final revision = owner.revision.value;
    if (_blocked.isEmpty || revision == _blockRevision) return;
    final generation = epoch;
    try {
      final ids = <int>{};
      var page = 1;
      while (true) {
        final result = await owner.api.get('blocked-users', page == 1 ? const {} : {'page': page});
        if (!active(generation) || revision != owner.revision.value) return;
        ids.addAll(result.list.map((j) => j['id'] as int));
        if (page >= result.lastPage) break;
        page++;
      }
      if (!active(generation) || revision != owner.revision.value) return;
      _blocked.retainAll(ids);
      notifyListeners();
    } catch (_) {
      // Retry on the next server-backed revision.
    }
  }
}

class CommunityVisibility extends StatelessWidget {
  const CommunityVisibility({super.key, required this.authorId, required this.child, this.hidden = const SizedBox.shrink()});
  final int authorId;
  final Widget child;
  final Widget hidden;

  @override
  Widget build(BuildContext context) {
    final actions = CommunityActions.current;
    return ListenableBuilder(listenable: actions, builder: (_, _) => actions.hides(authorId) ? hidden : child);
  }
}
