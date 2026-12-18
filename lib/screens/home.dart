import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/format.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../core/steps.dart';
import '../core/theme.dart';
import '../config.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/common.dart';
import 'chat.dart';
import 'diet.dart';
import 'exercises.dart';
import 'notifications.dart';
import 'schedule.dart';
import 'search.dart';
import 'shell.dart';
import 'workouts.dart';

extension type _Home(Json j) {
  int get unread => j['unread_notifications'] as int;
  DayStats get today => DayStats(j['today'] as Json);
  List<Category> get parts => [for (final c in j['exercise_categories'] as List) Category(c as Json)];
  List<Category> get equipment => [for (final c in j['equipment_categories'] as List) Category(c as Json)];
  List<Workout> get featured => [for (final c in j['featured_workouts'] as List) Workout(c as Json)];
  Workout? get workout => j['assigned_workout'] == null ? null : Workout(j['assigned_workout'] as Json);
  Diet? get diet => j['assigned_diet'] == null ? null : Diet(j['assigned_diet'] as Json);
  List<ScheduleEntry> get scheduled => [for (final c in j['scheduled_today'] as List) ScheduleEntry(c as Json)];
  bool get ai => j['ai_enabled'] as bool;
}

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  bool _ai = false;

  Future<(_Home, StepsState)> _load() async {
    // Send the phone's steps first, so the card shows the newest number.
    try {
      await session.steps.sync().timeout(const Duration(seconds: 8));
    } catch (_) {
      // The rest of the home screen does not depend on it.
    }
    final steps = await session.steps.state();
    final home = _Home((await session.api.get('home')).map);
    // The assistant route is intentionally unavailable until provider consent,
    // response reporting and server safety have approved contracts.
    if (mounted && _ai) setState(() => _ai = false);
    return (home, steps);
  }

  String _greeting(BuildContext context) {
    final hour = DateTime.now().hour;
    return hour < 12
        ? context.t.goodMorning
        : hour < 19
        ? context.t.goodAfternoon
        : context.t.goodEvening;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      floatingActionButton: _ai
          ? FloatingActionButton(
              heroTag: 'fab-home', // The tabs live side by side, so each button needs its own tag.
              tooltip: t.aiAssistant,
              onPressed: () => context.go(const ChatScreen()),
              child: const Icon(Icons.auto_awesome),
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: LoadView(
          load: _load,
          builder: (context, data, reload) {
            final (home, steps) = data;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                Row(
                  children: [
                    ListenableBuilder(listenable: session, builder: (_, _) => Avatar(session.user?.photoUrl, size: 48)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_greeting(context), style: muted(context)),
                          ListenableBuilder(
                            listenable: session,
                            builder: (_, _) => Text(
                              session.user?.name ?? '',
                              style: context.text.titleLarge,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: t.notifications,
                      icon: Badge.count(
                        count: home.unread,
                        isLabelVisible: home.unread > 0,
                        child: const Icon(Icons.notifications_outlined),
                      ),
                      onPressed: () async {
                        await context.go(const NotificationsScreen());
                        await reload();
                      },
                    ),
                  ],
                ),
                gap16,
                Panel(
                  onTap: () => context.go(const SearchScreen()),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      const Icon(Icons.search, color: Palette.silver),
                      const SizedBox(width: 12),
                      Text(t.search, style: muted(context)),
                    ],
                  ),
                ),
                const VerifyEmailCard(),
                SectionTitle(t.dailyProgress),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _StepsCard(stats: home.today, state: steps, reload: reload),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: WaterCard(stats: home.today)),
                    ],
                  ),
                ),
                if (home.scheduled.isNotEmpty) ...[
                  SectionTitle(t.today, action: t.tabSchedule, onAction: () => Shell.tab.value = Shell.schedule),
                  for (final s in home.scheduled)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ScheduleCard(entry: s),
                    ),
                ],
                SectionTitle(t.assignedWorkout),
                home.workout == null ? _Nothing(t.noAssignedWorkout) : WorkoutCard(home.workout!),
                SectionTitle(t.assignedDiet),
                home.diet == null ? _Nothing(t.noAssignedDiet) : DietCard(home.diet!),
                SectionTitle(t.bodyParts),
                _CategoryRow(
                  home.parts,
                  icon: Icons.accessibility_new,
                  open: (c) => ExerciseListScreen(title: c.name, categoryId: c.id),
                ),
                SectionTitle(t.byEquipment),
                _CategoryRow(
                  home.equipment,
                  icon: Icons.fitness_center,
                  open: (c) => ExerciseListScreen(title: c.name, equipmentId: c.id),
                ),
                SectionTitle(t.workouts, action: t.seeAll, onAction: () => context.go(const WorkoutListScreen())),
                for (final w in home.featured) Padding(padding: const EdgeInsets.only(bottom: 12), child: WorkoutCard(w)),
                if (home.featured.isEmpty) _Nothing(t.noWorkouts),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Nothing extends StatelessWidget {
  const _Nothing(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: muted(context));
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow(this.items, {required this.icon, required this.open});

  final List<Category> items;
  final IconData icon;
  final Widget Function(Category) open;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 92 + MediaQuery.textScalerOf(context).scale(44),
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(width: 12),
      itemBuilder: (context, i) => SizedBox(
        width: 96,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => context.go(open(items[i])),
          child: Column(
            children: [
              NetImage(items[i].imageUrl, icon: icon, width: 96, height: 84),
              gap8,
              Text(
                items[i].name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.text.bodySmall!.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The number, its target and how much of it is done.
class _Progress extends StatelessWidget {
  const _Progress({
    required this.icon,
    required this.label,
    required this.value,
    required this.target,
    required this.share,
    required this.child,
  });

  final IconData icon;
  final String label;
  final String value;
  final String target;
  final double share;
  final Widget child;

  @override
  Widget build(BuildContext context) => Panel(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Palette.gold, size: 20),
            const SizedBox(width: 6),
            Expanded(
              child: Text(label, style: context.text.bodySmall!.copyWith(color: Palette.silver)),
            ),
          ],
        ),
        gap8,
        Text(value, style: context.text.headlineMedium),
        Text(target, style: context.text.bodySmall!.copyWith(color: Palette.silver)),
        gap12,
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: share.clamp(0, 1), minHeight: 8, backgroundColor: Palette.raised),
        ),
        const Spacer(),
        gap8,
        child,
      ],
    ),
  );
}

class _StepsCard extends StatelessWidget {
  const _StepsCard({required this.stats, required this.state, required this.reload});

  final DayStats stats;
  final StepsState state;
  final Future<void> Function() reload;

  Future<bool> _explainSync(BuildContext context) async {
    final spanish = session.languageCode == 'es';
    return await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: Text(spanish ? 'Sincronizar pasos' : 'Sync steps'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              spanish
                  ? 'Revon lee los pasos de hoy y ayer de Apple Health o Health Connect y envía la fecha, el total y el origen a tu cuenta. Es opcional. Puedes desconectar la sincronización en Ajustes; el permiso del dispositivo se gestiona en Apple Health o Health Connect. Los pasos ya enviados requieren una solicitud de eliminación de datos.'
                  : 'Revon reads today’s and yesterday’s steps from Apple Health or Health Connect and sends the date, total and source to your account. This is optional. You can disconnect sync in Settings; manage device access in Apple Health or Health Connect. Steps already sent require a data deletion request.',
            ),
            TextButton(
              onPressed: () => launchUrl(privacyPolicyUrl(session.languageCode), mode: LaunchMode.externalApplication),
              child: Text(context.t.privacyPolicy),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(spanish ? 'Ahora no' : 'Not now')),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(spanish ? 'Permitir sincronización' : 'Allow account sync'),
          ),
        ],
      ),
    ) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final steps = stats.steps;
    return _Progress(
      icon: Icons.directions_walk,
      label: t.stepsCount,
      value: steps == null ? '–' : context.number(steps),
      target: t.ofTarget(context.number(stats.stepsTarget)),
      share: stats.stepsTarget > 0 ? (steps ?? 0) / stats.stepsTarget : 0,
      child: switch (state) {
        StepsState.connected => Text(
          steps == null ? t.noStepsYet : t.fromYourPhone,
          style: context.text.bodySmall!.copyWith(color: Palette.silver),
        ),
        StepsState.unsupported => Text(t.stepsUnsupported, style: context.text.bodySmall!.copyWith(color: Palette.silver)),
        StepsState.notConnected => BusyButton(
          outlined: true,
          label: t.connect,
          onPressed: () => context.attempt(() async {
            final uid = session.uid;
            final epoch = session.generation;
            if (session.steps is PhoneSteps) {
              final phone = session.steps as PhoneSteps;
              if (!await _explainSync(context)) return null;
              if (uid == null || !session.current(epoch) || session.uid != uid) return null;
              await phone.consent.grant(uid);
              bool connected;
              try {
                connected = await phone.connect();
              } catch (_) {
                await phone.consent.withdraw(uid);
                rethrow;
              }
              if (!connected) await phone.consent.withdraw(uid);
              if (connected && session.current(epoch)) await reload();
              return connected ? null : t.stepsNotAllowed;
            }
            if (!session.current(epoch)) return null;
            final connected = await session.steps.connect();
            if (connected) await reload();
            return connected ? null : t.stepsNotAllowed;
          }),
        ),
      },
    );
  }
}

class WaterCard extends StatefulWidget {
  const WaterCard({super.key, required this.stats});

  final DayStats stats;

  @override
  State<WaterCard> createState() => _WaterCardState();
}

class _WaterCardState extends State<WaterCard> {
  static const _glass = 250;
  late DayStats _stats = widget.stats;
  bool _busy = false;

  @override
  void didUpdateWidget(WaterCard old) {
    super.didUpdateWidget(old);
    _stats = widget.stats;
  }

  Future<void> _add(int ml) async {
    setState(() => _busy = true);
    await context.attempt(() async {
      final result = await session.api.put('tracking/water', {'add_ml': ml});
      if (mounted) setState(() => _stats = DayStats(result.map));
      return null;
    });
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return _Progress(
      icon: Icons.water_drop_outlined,
      label: t.waterIntake,
      value: t.ml(context.number(_stats.water)),
      target: t.ofTarget(t.ml(context.number(_stats.waterTarget))),
      share: _stats.water / _stats.waterTarget,
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: IconButton.outlined(
              tooltip: t.removeGlass,
              onPressed: _busy || _stats.water == 0 ? null : () => _add(-_glass),
              icon: const Icon(Icons.remove),
            ),
          ),
          Expanded(
            child: IconButton.filled(tooltip: t.addGlass, onPressed: _busy ? null : () => _add(_glass), icon: const Icon(Icons.add)),
          ),
        ],
      ),
    );
  }
}

/// Asks people who registered with a password to confirm their email address.
class VerifyEmailCard extends StatelessWidget {
  const VerifyEmailCard({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      if (session.auth.provider != 'password' || (session.user?.emailVerified ?? true)) return const SizedBox.shrink();
      final t = context.t;
      return Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.verifyEmailTitle, style: context.text.titleMedium),
              Text(t.verifyEmailText(session.user?.email ?? ''), style: muted(context)),
              gap8,
              Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () => context.attempt(() async {
                      await session.auth.reload();
                      if (!session.auth.emailVerified) return t.notVerifiedYet;
                      await session.open();
                      return t.emailVerified;
                    }),
                    child: Text(t.iVerified),
                  ),
                  TextButton(
                    onPressed: () => context.attempt(() async {
                      await session.auth.sendVerification();
                      return t.emailSent;
                    }),
                    child: Text(t.sendAgain),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
