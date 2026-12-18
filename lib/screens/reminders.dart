import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// Daily reminders. The server sends them as push messages at the user's local time.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  Future<void> _toggle(BuildContext context, Reminder r, bool on) async {
    final done = await context.attempt(() async {
      await session.api.put('reminders/${r.id}', {'type': r.type.value, 'title': r.title, 'time': r.time, 'days': r.days, 'is_active': on});
      return null;
    });
    if (done) session.changed();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.dailyReminders)),
      floatingActionButton: FloatingActionButton(
        tooltip: t.newReminder,
        onPressed: () => context.go(const ReminderFormScreen()),
        child: const Icon(Icons.add),
      ),
      body: LoadView(
        load: () async => [for (final j in (await session.api.get('reminders')).list) Reminder(j)],
        builder: (context, reminders, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            if (reminders.isEmpty) EmptyView(icon: Icons.alarm, title: t.noReminders, text: t.noRemindersText),
            for (final r in reminders)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Panel(
                  onTap: () => context.go(ReminderFormScreen(reminder: r)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.clock(r.time), style: context.text.headlineSmall),
                            Text(r.title ?? r.type.label, style: context.text.titleMedium),
                            Text(
                              r.days.length == 7 ? t.everyDay : r.days.map((d) => context.weekdayName(d, short: true)).join(', '),
                              style: context.text.bodySmall!.copyWith(color: Palette.silver),
                            ),
                          ],
                        ),
                      ),
                      Switch(value: r.active, onChanged: (on) => _toggle(context, r, on)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ReminderFormScreen extends StatefulWidget {
  const ReminderFormScreen({super.key, this.reminder});

  final Reminder? reminder;

  @override
  State<ReminderFormScreen> createState() => _ReminderFormScreenState();
}

class _ReminderFormScreenState extends State<ReminderFormScreen> {
  late final _r = widget.reminder;
  late Object _type = _r?.type.value ?? 'water';
  late TimeOfDay _time = _r == null ? const TimeOfDay(hour: 9, minute: 0) : parseTime(_r.time);
  late Set<int> _days = _r?.days.toSet() ?? {1, 2, 3, 4, 5, 6, 7};
  late final _title = TextEditingController(text: _r?.title);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  bool get _complete => _days.isNotEmpty && (_type != 'custom' || _title.text.trim().isNotEmpty);

  Future<void> _save() async {
    final body = {
      'type': _type,
      'title': _title.text.trim().isEmpty ? null : _title.text.trim(),
      'time': hhmm(_time),
      'days': _days.toList()..sort(),
      'is_active': _r?.active ?? true,
    };
    _close(
      await context.attempt(() async {
        final result = _r == null ? await session.api.post('reminders', body) : await session.api.put('reminders/${_r.id}', body);
        return result.message;
      }),
    );
  }

  Future<void> _delete() async {
    final t = context.t;
    if (!await context.confirm(t.deleteReminder, yes: t.delete) || !mounted) return;
    _close(await context.attempt(() async => (await session.api.delete('reminders/${_r!.id}')).message));
  }

  void _close(bool done) {
    if (!done || !mounted) return;
    session.changed();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(
        title: Text(_r == null ? t.newReminder : t.edit),
        actions: [if (_r != null) IconButton(tooltip: t.delete, icon: const Icon(Icons.delete_outline), onPressed: _delete)],
      ),
      body: LoadView(
        load: session.config,
        builder: (context, config, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 0,
              children: [
                for (final o in config.options('reminder_types'))
                  ChoiceChip(label: Text(o.label), selected: _type == o.value, onSelected: (_) => setState(() => _type = o.value)),
              ],
            ),
            gap16,
            TextField(
              controller: _title,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: t.reminderText, helperText: _type == 'custom' ? null : t.optional),
            ),
            gap8,
            OutlinedButton.icon(
              icon: const Icon(Icons.schedule),
              label: Text(_time.format(context)),
              onPressed: () async {
                final time = await showTimePicker(context: context, initialTime: _time);
                if (time != null) setState(() => _time = time);
              },
            ),
            SectionTitle(t.repeatOn),
            WeekdayPicker(
              names: [for (var d = 1; d <= 7; d++) context.weekdayName(d, short: true)],
              selected: _days,
              onChanged: (d) => setState(() => _days = d),
            ),
            gap24,
            BusyButton(label: t.save, onPressed: _complete ? _save : null),
          ],
        ),
      ),
    );
  }
}
