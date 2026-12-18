import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'history.dart';
import 'workouts.dart';

class ScheduleTab extends StatefulWidget {
  const ScheduleTab({super.key});

  @override
  State<ScheduleTab> createState() => _ScheduleTabState();
}

class _ScheduleTabState extends State<ScheduleTab> {
  late DateTime _day = DateUtils.dateOnly(DateTime.now());
  late DateTime _month = DateTime(_day.year, _day.month);

  String get _key => isoDay(_month).substring(0, 7);

  void _move(int by) => setState(() {
    _month = DateTime(_month.year, _month.month + by);
    final now = DateTime.now();
    final current = now.year == _month.year && now.month == _month.month;
    _day = current ? DateUtils.dateOnly(now) : _month;
  });

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.tabSchedule),
        actions: [
          IconButton(tooltip: t.workoutHistory, icon: const Icon(Icons.history), onPressed: () => context.go(const WorkoutHistoryScreen())),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab-schedule', // The tabs live side by side, so each button needs its own tag.
        tooltip: t.addToCalendar,
        onPressed: () => context.go(ScheduleFormScreen(date: _day)),
        child: const Icon(Icons.add),
      ),
      body: LoadView(
        on: _key,
        load: () async => [
          for (final j in (await session.api.get('schedule', {'month': _key})).list) ScheduleEntry(j),
        ],
        builder: (context, entries, _) {
          final today = entries.where((e) => DateUtils.isSameDay(e.date, _day)).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
            children: [
              Row(
                children: [
                  IconButton(tooltip: t.previousMonth, icon: const Icon(Icons.chevron_left), onPressed: () => _move(-1)),
                  Expanded(
                    child: Text(context.month(_month), textAlign: TextAlign.center, style: context.text.titleLarge),
                  ),
                  IconButton(tooltip: t.nextMonth, icon: const Icon(Icons.chevron_right), onPressed: () => _move(1)),
                ],
              ),
              _MonthGrid(month: _month, selected: _day, entries: entries, onPick: (d) => setState(() => _day = d)),
              SectionTitle(context.weekday(_day)),
              if (today.isEmpty) Text(t.nothingPlanned, style: muted(context)),
              for (final e in today)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ScheduleCard(entry: e),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.month, required this.selected, required this.entries, required this.onPick});

  final DateTime month;
  final DateTime selected;
  final List<ScheduleEntry> entries;
  final ValueChanged<DateTime> onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final blanks = month.weekday - 1;
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Column(
        children: [
          Row(
            children: [
              for (var d = 1; d <= 7; d++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      context.weekdayName(d, short: true),
                      textAlign: TextAlign.center,
                      style: context.text.bodySmall!.copyWith(color: Palette.muted),
                    ),
                  ),
                ),
            ],
          ),
          GridView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisExtent: 52),
            itemCount: blanks + days,
            itemBuilder: (context, i) {
              if (i < blanks) return const SizedBox.shrink();
              final date = DateTime(month.year, month.month, i - blanks + 1);
              final mine = entries.where((e) => DateUtils.isSameDay(e.date, date)).toList();
              final picked = DateUtils.isSameDay(date, selected);
              final now = DateUtils.isSameDay(date, DateTime.now());
              return Semantics(
                button: true,
                selected: picked,
                label: '${context.weekday(date)}. ${t.plannedCount(mine.length)}',
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onPick(date),
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: picked ? Palette.gold : null,
                      border: now && !picked ? Border.all(color: Palette.gold) : null,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${date.day}',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: picked ? Palette.ink : Colors.white),
                        ),
                        SizedBox(
                          height: 8,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 3,
                            children: [
                              // Filled when done, a ring while still planned.
                              for (final e in mine.take(3))
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: e.done ? (picked ? Palette.ink : Palette.gold) : null,
                                    border: Border.all(color: picked ? Palette.ink : Palette.gold, width: 1.5),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class ScheduleCard extends StatelessWidget {
  const ScheduleCard({super.key, required this.entry});

  final ScheduleEntry entry;

  Future<void> _complete(BuildContext context) async {
    final done = await context.attempt(() async => (await session.api.post('schedule/${entry.id}/complete')).message);
    if (done) session.changed();
  }

  Future<void> _remove(BuildContext context) async {
    final t = context.t;
    if (!await context.confirm(t.removeFromCalendar, yes: t.remove) || !context.mounted) return;
    final done = await context.attempt(() async => (await session.api.delete('schedule/${entry.id}')).message);
    if (done) session.changed();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final details = [
      if (entry.time != null) context.clock(entry.time!),
      if (entry.dayNumber != null) t.dayNumber(entry.dayNumber!),
      if (entry.byCoach) t.byCoach,
      ?entry.notes,
    ].join(' · ');
    return Panel(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      onTap: entry.workoutId == null || entry.done
          ? null
          : () => context.go(WorkoutScreen(id: entry.workoutId!, title: entry.title, schedule: entry)),
      child: Row(
        children: [
          IconButton(
            tooltip: entry.done ? t.completed : t.markCompleted,
            iconSize: 30,
            icon: Icon(entry.done ? Icons.check_circle : Icons.circle_outlined, color: entry.done ? Palette.gold : Palette.muted),
            onPressed: entry.done ? null : () => _complete(context),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.title, style: context.text.titleMedium),
                if (details.isNotEmpty) Text(details, style: context.text.bodySmall!.copyWith(color: Palette.silver)),
              ],
            ),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: t.more,
            icon: const Icon(Icons.more_vert, color: Palette.silver),
            onSelected: (run) => run(),
            itemBuilder: (_) => [
              if (!entry.done)
                PopupMenuItem(
                  value: () => context.go(ScheduleFormScreen(entry: entry)),
                  child: Text(t.edit),
                ),
              PopupMenuItem(value: () => _remove(context), child: Text(t.remove)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Add or change a calendar entry: a workout plan or any other activity.
class ScheduleFormScreen extends StatefulWidget {
  const ScheduleFormScreen({super.key, this.date, this.workout, this.entry});

  final DateTime? date;
  final Workout? workout;
  final ScheduleEntry? entry;

  @override
  State<ScheduleFormScreen> createState() => _ScheduleFormScreenState();
}

class _ScheduleFormScreenState extends State<ScheduleFormScreen> {
  static const _reminders = [0, 10, 30, 60];

  late final _entry = widget.entry;
  late bool _plan = widget.workout != null || _entry == null || _entry.workoutId != null;
  late int? _workoutId = widget.workout?.id ?? _entry?.workoutId;
  late int? _dayNumber = _entry?.dayNumber;
  late final _title = TextEditingController(text: _entry != null && _entry.workoutId == null ? _entry.title : '');
  late final _notes = TextEditingController(text: _entry?.notes);
  late DateTime _date = _entry?.date ?? widget.date ?? DateUtils.dateOnly(DateTime.now());
  late TimeOfDay? _time = _entry?.time == null ? null : parseTime(_entry!.time!);
  late int? _remind = _entry?.remindBefore;

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  bool get _complete => _plan ? _workoutId != null : _title.text.trim().isNotEmpty;

  Future<void> _save() async {
    final saved = await context.attempt(() async {
      final body = {
        'workout_plan_id': _plan ? _workoutId : null,
        'day_number': _plan ? _dayNumber : null,
        'title': _plan ? null : _title.text.trim(),
        'notes': _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        'scheduled_date': isoDay(_date),
        'scheduled_time': _time == null ? null : hhmm(_time!),
        'remind_minutes_before': _time == null ? null : _remind,
      };
      final result = _entry == null ? await session.api.post('schedule', body) : await session.api.put('schedule/${_entry.id}', body);
      return result.message;
    });
    if (!saved || !mounted) return;
    session.changed();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(_entry == null ? t.addToCalendar : t.edit)),
      body: LoadView(
        load: () async => [
          for (final j in (await session.api.get('workouts', {'per_page': 50})).list) Workout(j),
        ],
        builder: (context, workouts, _) {
          final options = {
            for (final w in workouts) w.id: w.name,
            // An assigned plan may be hidden from the general list.
            if (widget.workout case final w?) w.id: w.name,
            ?_entry?.workoutId: _entry?.title ?? '',
          };
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: true, label: Text(t.workoutPlan)),
                  ButtonSegment(value: false, label: Text(t.otherActivity)),
                ],
                selected: {_plan},
                onSelectionChanged: (s) => setState(() => _plan = s.first),
              ),
              gap16,
              if (_plan)
                DropdownButtonFormField<int>(
                  initialValue: options.containsKey(_workoutId) ? _workoutId : null,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: t.workoutPlan),
                  items: [
                    for (final e in options.entries)
                      DropdownMenuItem(
                        value: e.key,
                        child: Text(e.value, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (v) => setState(() {
                    _workoutId = v;
                    _dayNumber = null;
                  }),
                )
              else
                TextField(
                  controller: _title,
                  maxLength: 150,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: t.activityName, hintText: t.activityHint),
                  onChanged: (_) => setState(() {}),
                ),
              gap16,
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.event),
                      label: Text(context.day(_date)),
                      onPressed: () async {
                        final now = DateTime.now();
                        final date = await showDatePicker(
                          context: context,
                          initialDate: _date,
                          firstDate: DateTime(now.year - 1),
                          lastDate: DateTime(now.year + 1, 12, 31),
                        );
                        if (date != null) setState(() => _date = date);
                      },
                    ),
                  ),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.schedule),
                      label: Text(_time == null ? t.addTime : _time!.format(context)),
                      onPressed: () async {
                        final time = await showTimePicker(context: context, initialTime: _time ?? const TimeOfDay(hour: 18, minute: 0));
                        if (time != null) setState(() => _time = time);
                      },
                    ),
                  ),
                ],
              ),
              if (_time != null) ...[
                gap16,
                DropdownButtonFormField<int?>(
                  initialValue: _remind,
                  decoration: InputDecoration(labelText: t.reminder),
                  items: [
                    DropdownMenuItem(value: null, child: Text(t.noReminder)),
                    for (final m in {..._reminders, ?_remind})
                      DropdownMenuItem(value: m, child: Text(m == 0 ? t.atStart : t.minutesBefore(m))),
                  ],
                  onChanged: (v) => setState(() => _remind = v),
                ),
              ],
              gap16,
              TextField(
                controller: _notes,
                maxLength: 500,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: t.notes, helperText: t.optional),
              ),
              gap16,
              BusyButton(label: t.save, onPressed: _complete ? _save : null),
            ],
          );
        },
      ),
    );
  }
}
