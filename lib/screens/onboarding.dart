import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/format.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// Reads "72,5" as well as "72.5".
double? readNumber(String text) => double.tryParse(text.trim().replaceAll(',', '.'));

Future<DateTime?> pickBirthDate(BuildContext context, DateTime? current) {
  final now = DateTime.now();
  final latest = DateTime(now.year - 13, now.month, now.day);
  return showDatePicker(
    context: context,
    initialDate: current ?? DateTime(now.year - 25, now.month, now.day),
    firstDate: DateTime(now.year - 109),
    lastDate: latest,
    initialDatePickerMode: DatePickerMode.year,
    helpText: context.t.birthDate,
  );
}

class NumberField extends StatelessWidget {
  const NumberField({super.key, required this.controller, required this.label, required this.unit, this.helper, this.onChanged});

  final TextEditingController controller;
  final String label;
  final String unit;
  final String? helper;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
    onChanged: (_) => onChanged?.call(),
    decoration: InputDecoration(labelText: label, suffixText: unit, helperText: helper),
  );
}

/// Four short steps, only what the plans and the assistant need.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _steps = 4;

  late Future<(AppConfig, List<Category>)> _data = _load();
  int _step = 0;

  Object? _gender;
  DateTime? _birth;
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _target = TextEditingController();
  int? _goal;
  Object? _activity;
  Object? _experience;
  Set<int> _days = {};

  @override
  void dispose() {
    _height.dispose();
    _weight.dispose();
    _target.dispose();
    super.dispose();
  }

  Future<(AppConfig, List<Category>)> _load() async {
    final results = await Future.wait([session.config(), session.api.get('goals')]);
    return (results[0] as AppConfig, [for (final g in (results[1] as ApiResult).list) Category(g)]);
  }

  bool get _complete {
    bool between(TextEditingController c, double low, double high) => switch (readNumber(c.text)) {
      final v? => v >= low && v <= high,
      _ => false,
    };
    return switch (_step) {
      0 => _gender != null && _birth != null,
      1 => between(_height, 80, 260) && between(_weight, 25, 400) && (_target.text.isEmpty || between(_target, 25, 400)),
      2 => _goal != null,
      _ => _activity != null && _experience != null && _days.isNotEmpty,
    };
  }

  Future<void> _next() async {
    FocusScope.of(context).unfocus();
    if (_step < _steps - 1) return setState(() => _step++);
    final saved = await context.attempt(() async {
      final result = await session.api.post('profile/onboarding', {
        'gender': _gender,
        'date_of_birth': isoDay(_birth!),
        'height_cm': readNumber(_height.text),
        'weight_kg': readNumber(_weight.text),
        'target_weight_kg': readNumber(_target.text),
        'fitness_goal_id': _goal,
        'activity_level': _activity,
        'workout_experience': _experience,
        'preferred_workout_days': _days.toList()..sort(),
      });
      await session.setUser(AppUser(result.map));
      return null;
    });
    if (saved) session.finishOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) => didPop ? null : setState(() => _step--),
      child: Scaffold(
        appBar: AppBar(
          leading: _step == 0 ? null : BackButton(onPressed: () => setState(() => _step--)),
          title: Text(t.stepOf(_step + 1, _steps), style: muted(context)),
          actions: [if (_step == 0) TextButton(onPressed: session.signOut, child: Text(t.logout))],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(value: (_step + 1) / _steps, backgroundColor: Palette.raised),
          ),
        ),
        body: SafeArea(
          child: FutureBuilder(
            future: _data,
            builder: (context, snap) {
              if (snap.hasError) return ErrorView(error: snap.error!, retry: () => setState(() => _data = _load()));
              if (!snap.hasData) return const Center(child: CircularProgressIndicator());
              return Column(
                children: [
                  Expanded(
                    child: ListView(
                      key: ValueKey(_step),
                      padding: const EdgeInsets.all(24),
                      children: _page(context, snap.data!.$1, snap.data!.$2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: BusyButton(label: _step == _steps - 1 ? t.finish : t.continueLabel, onPressed: _complete ? _next : null),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _page(BuildContext context, AppConfig config, List<Category> goals) {
    final t = context.t;
    Widget title(String s) => Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Text(s, style: context.text.headlineMedium),
    );
    Widget label(String s) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(s, style: context.text.titleMedium),
    );
    List<Widget> choices(String name, Object? selected, ValueChanged<Object> onPick) => [
      for (final o in config.options(name))
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: ChoiceTile(title: o.label, selected: selected == o.value, onTap: () => setState(() => onPick(o.value))),
        ),
    ];
    return switch (_step) {
      0 => [
        title(t.aboutYou),
        Text(t.gender, style: context.text.titleMedium),
        const SizedBox(height: 10),
        ...choices('genders', _gender, (v) => _gender = v),
        label(t.birthDate),
        OutlinedButton.icon(
          icon: const Icon(Icons.cake_outlined),
          label: Text(_birth == null ? t.chooseDate : context.day(_birth!)),
          onPressed: () async {
            final date = await pickBirthDate(context, _birth);
            if (date != null) setState(() => _birth = date);
          },
        ),
      ],
      1 => [
        title(t.yourBody),
        NumberField(controller: _height, label: t.height, unit: 'cm', onChanged: () => setState(() {})),
        gap16,
        NumberField(controller: _weight, label: t.currentWeight, unit: 'kg', onChanged: () => setState(() {})),
        gap16,
        NumberField(controller: _target, label: t.targetWeight, unit: 'kg', helper: t.optional, onChanged: () => setState(() {})),
      ],
      2 => [
        title(t.yourGoal),
        for (final g in goals)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ChoiceTile(title: g.name, subtitle: g.description, selected: _goal == g.id, onTap: () => setState(() => _goal = g.id)),
          ),
      ],
      _ => [
        title(t.yourTraining),
        Text(t.activityLevel, style: context.text.titleMedium),
        const SizedBox(height: 10),
        ...choices('activity_levels', _activity, (v) => _activity = v),
        label(t.workoutExperience),
        ...choices('workout_experience', _experience, (v) => _experience = v),
        label(t.workoutDays),
        WeekdayPicker(
          names: [for (var d = 1; d <= 7; d++) context.weekdayName(d, short: true)],
          selected: _days,
          onChanged: (d) => setState(() => _days = d),
        ),
      ],
    };
  }
}
