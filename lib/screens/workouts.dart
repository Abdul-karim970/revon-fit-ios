import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/models.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'exercises.dart';
import 'schedule.dart';

class WorkoutCard extends StatelessWidget {
  const WorkoutCard(this.workout, {super.key});

  final Workout workout;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Panel(
      padding: const EdgeInsets.all(12),
      onTap: () => context.go(WorkoutScreen(id: workout.id, title: workout.name)),
      child: Row(
        children: [
          NetImage(workout.imageUrl, icon: Icons.assignment_outlined, width: 84, height: 84),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(workout.name, style: context.text.titleMedium),
                gap4,
                Facts([
                  (Icons.schedule, t.minutes(workout.minutes)),
                  (Icons.signal_cellular_alt, workout.difficulty.label),
                  (Icons.event_repeat, t.daysPerWeek(workout.daysPerWeek)),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WorkoutListScreen extends StatefulWidget {
  const WorkoutListScreen({super.key});

  @override
  State<WorkoutListScreen> createState() => _WorkoutListScreenState();
}

class _WorkoutListScreenState extends State<WorkoutListScreen> {
  String _term = '';
  int? _goal;
  Map<int, String> _goals = {};

  @override
  void initState() {
    super.initState();
    session.api
        .get('goals')
        .then((r) {
          if (mounted) setState(() => _goals = {for (final g in r.list) Category(g).id: Category(g).name});
        }).catchError((Object error) {
          if (mounted) context.say(context.explain(error));
        });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.workouts)),
      body: SafeArea(
        child: PagedList(
          path: 'workouts',
          query: {'q': _term, 'goal_id': _goal},
          header: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: SearchField(hint: t.searchWorkouts, onChanged: (v) => setState(() => _term = v)),
            ),
            if (_goals.isNotEmpty) FilterChips(options: _goals, selected: _goal, onChanged: (v) => setState(() => _goal = v)),
          ],
          item: (_, json, _) => WorkoutCard(Workout(json)),
          empty: EmptyView(icon: Icons.assignment_outlined, title: t.noWorkouts),
        ),
      ),
    );
  }
}

/// A heart that saves a workout or diet.
class FavoriteButton extends StatefulWidget {
  const FavoriteButton({super.key, required this.type, required this.id, required this.initial});

  final String type;
  final int id;
  final bool initial;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  late bool _on = widget.initial;
  bool _busy = false;

  @override
  void didUpdateWidget(FavoriteButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id || oldWidget.type != widget.type) _on = widget.initial;
  }

  Future<void> _toggle() async {
    if (_busy) return;
    _busy = true;
    final path = 'favorites/${widget.type}/${widget.id}';
    final next = !_on;
    setState(() => _on = next);
    final worked = await context.attempt(() async {
      final result = next ? await session.api.put(path) : await session.api.delete(path);
      return result.message;
    });
    if (mounted) setState(() {
      if (!worked) _on = !next;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: _on ? context.t.removeFavorite : context.t.addFavorite,
    icon: Icon(_on ? Icons.favorite : Icons.favorite_border, color: _on ? Palette.gold : null),
    onPressed: _busy ? null : _toggle,
  );
}

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key, required this.id, required this.title, this.schedule});

  final int id;
  final String title;

  /// Set when opened from the calendar, so finishing also completes that entry.
  final ScheduleEntry? schedule;

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  int? _day;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: LoadView(
        load: () async => Workout((await session.api.get('workouts/${widget.id}')).map),
        builder: (context, w, _) {
          final days = w.days;
          final wanted = _day ?? widget.schedule?.dayNumber;
          final day = days.where((d) => d.number == wanted).firstOrNull ?? days.firstOrNull;
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: pagePadding,
                  children: [
                    NetImage(w.imageUrl, icon: Icons.assignment_outlined, height: 180, radius: 14),
                    gap12,
                    Row(
                      children: [
                        Expanded(child: Text(w.goal.name, style: muted(context))),
                        IconButton(
                          tooltip: t.addToCalendar,
                          icon: const Icon(Icons.calendar_month_outlined),
                          onPressed: () => context.go(ScheduleFormScreen(workout: w)),
                        ),
                        FavoriteButton(type: 'workouts', id: w.id, initial: w.isFavorite),
                      ],
                    ),
                    Facts([
                      (Icons.schedule, t.minutes(w.minutes)),
                      (Icons.signal_cellular_alt, w.difficulty.label),
                      (Icons.event_repeat, t.daysPerWeek(w.daysPerWeek)),
                    ]),
                    gap12,
                    Text(w.description, style: context.text.bodyLarge),
                    SectionTitle(t.exercises),
                    if (days.length > 1)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Wrap(
                          spacing: 8,
                          children: [
                            for (final d in days)
                              ChoiceChip(
                                label: Text(t.dayNumber(d.number)),
                                selected: d.number == day?.number,
                                onSelected: (_) => setState(() => _day = d.number),
                              ),
                          ],
                        ),
                      ),
                    for (final item in day?.items ?? const <PlanItem>[])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Panel(
                          padding: const EdgeInsets.all(12),
                          onTap: () => context.go(ExerciseScreen(exercise: item.exercise)),
                          child: Row(
                            children: [
                              NetImage(item.exercise.imageUrl, icon: Icons.fitness_center, width: 60, height: 60),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.exercise.name, style: context.text.titleMedium),
                                    Text(describeItem(context, item), style: context.text.bodySmall!.copyWith(color: Palette.silver)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (day != null && day.items.isEmpty) Text(t.noExercises, style: muted(context)),
                  ],
                ),
              ),
              if (day != null && day.items.isNotEmpty)
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: BusyButton(
                      label: t.startWorkout,
                      icon: const Icon(Icons.play_arrow),
                      onPressed: () async => context.go(WorkoutRunScreen(workout: w, day: day, schedule: widget.schedule)),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// "3 sets of 8-12" or "3 sets of 40 s", then the rest.
String describeItem(BuildContext context, PlanItem item) {
  final t = context.t;
  final amount = [if (item.reps case final reps?) t.repsCount(reps), if (item.seconds != null) t.seconds(item.seconds!)].join(' · ');
  return [
    if (item.sets != null) t.setsCount(item.sets!),
    amount,
    if (item.rest > 0) t.restFor(item.rest),
  ].where((s) => s.isNotEmpty).join(' · ');
}

/// Guides through one workout: tick exercises, rest, finish.
class WorkoutRunScreen extends StatefulWidget {
  const WorkoutRunScreen({super.key, required this.workout, required this.day, this.schedule});

  final Workout workout;
  final PlanDay day;
  final ScheduleEntry? schedule;

  @override
  State<WorkoutRunScreen> createState() => _WorkoutRunScreenState();
}

class _WorkoutRunScreenState extends State<WorkoutRunScreen> {
  final _elapsed = Stopwatch()..start();
  final _done = <int>{};
  late final Timer _ticker;
  Stopwatch? _restClock;
  int _restSeconds = 0;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker.cancel();
    _elapsed.stop();
    _restClock?.stop();
    super.dispose();
  }

  void _tick() {
    if (_restClock != null && _restClock!.elapsed.inSeconds >= _restSeconds) {
      _restClock = null;
      HapticFeedback.heavyImpact();
    }
    setState(() {});
  }

  void _toggle(int i, PlanItem item) => setState(() {
    if (_done.remove(i)) return;
    _done.add(i);
    if (item.rest > 0 && _done.length < widget.day.items.length) {
      _restSeconds = item.rest;
      _restClock = Stopwatch()..start();
    }
  });

  Future<void> _finish() async {
    final t = context.t;
    final items = widget.day.items;
    if (_done.length < items.length &&
        !await context.confirm(t.finishEarly, text: t.finishEarlyText(_done.length, items.length), yes: t.finish, danger: false)) {
      return;
    }
    if (!mounted) return;
    final saved = await context.attempt(() async {
      final path = widget.schedule == null ? 'workouts/${widget.workout.id}/complete' : 'schedule/${widget.schedule!.id}/complete';
      await session.api.post(path, {
        'day_number': widget.day.number,
        'duration_minutes': _elapsed.elapsed.inMinutes.clamp(1, 600),
        'exercises': [
          for (final i in _done.toList()..sort())
            {
              'exercise_id': items[i].exercise.id,
              'sets': items[i].sets,
              // "8-12" is a plan, not what was done, so a range is not logged as a number.
              'reps': int.tryParse(items[i].reps ?? ''),
              'duration_seconds': items[i].seconds,
            },
        ],
      });
      return t.workoutDone;
    });
    if (!saved || !mounted) return;
    session.changed();
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  static String _time(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final rest = _restClock == null ? null : Duration(seconds: _restSeconds) - _restClock!.elapsed;
    final items = widget.day.items;
    return PopScope(
      canPop: _done.isEmpty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await context.confirm(t.leaveWorkout, text: t.leaveWorkoutText, yes: t.leave);
        if (leave && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.workout.name),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text(_time(_elapsed.elapsed), style: context.text.titleLarge!.copyWith(color: Palette.gold)),
            ),
          ],
        ),
        body: Column(
          children: [
            LinearProgressIndicator(value: items.isEmpty ? 0 : _done.length / items.length, backgroundColor: Palette.raised),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                separatorBuilder: (_, _) => gap12,
                itemBuilder: (context, i) {
                  final done = _done.contains(i);
                  return Panel(
                    color: done ? Palette.raised : Palette.card,
                    padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
                    onTap: () => _toggle(i, items[i]),
                    child: Row(
                      children: [
                        Icon(
                          done ? Icons.check_circle : Icons.circle_outlined,
                          size: 30,
                          color: done ? Palette.gold : Palette.muted,
                          semanticLabel: done ? t.completed : t.notCompleted,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(items[i].exercise.name, style: context.text.titleMedium),
                              Text(describeItem(context, items[i]), style: muted(context)),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: t.instructions,
                          icon: const Icon(Icons.info_outline),
                          onPressed: () => context.go(ExerciseScreen(exercise: items[i].exercise)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: rest != null && rest > Duration.zero
                    ? Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${t.rest} ${_time(rest + const Duration(milliseconds: 900))}',
                              style: context.text.headlineSmall!.copyWith(color: Palette.gold),
                            ),
                          ),
                          OutlinedButton(onPressed: () => setState(() => _restClock = null), child: Text(t.skip)),
                        ],
                      )
                    : BusyButton(label: t.finishWorkout, icon: const Icon(Icons.flag_outlined), onPressed: _finish),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
