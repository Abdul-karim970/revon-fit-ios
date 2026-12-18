import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../widgets/charts.dart';
import '../widgets/common.dart';
import 'onboarding.dart';

class MetricsScreen extends StatefulWidget {
  const MetricsScreen({super.key});

  @override
  State<MetricsScreen> createState() => _MetricsScreenState();
}

class _MetricsScreenState extends State<MetricsScreen> {
  int _days = 30;

  Future<void> _addWeight() async {
    final t = context.t;
    final weight = TextEditingController();
    final value = await showDialog<double>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(t.recordWeight),
        content: NumberField(controller: weight, label: t.weight, unit: 'kg'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(t.cancel)),
          TextButton(onPressed: () => Navigator.pop(c, readNumber(weight.text)), child: Text(t.save)),
        ],
      ),
    );
    weight.dispose();
    if (value == null || !mounted) return;
    if (!value.isFinite || value < 20 || value > 500) {
      context.say(t.errorUnknown);
      return;
    }
    final saved = await context.attempt(() async {
      final result = await session.api.post('tracking/weight', {'weight_kg': value});
      await session.refreshUser();
      return result.message;
    });
    if (saved) session.changed();
  }

  /// Days for short ranges, weekly totals for long ones, so bars stay readable.
  List<ChartPoint> _series(List<MetricDay> days, num? Function(MetricDay) read, {bool average = false}) {
    if (days.length <= 31) return [for (final d in days) (date: d.date, value: read(d)?.toDouble())];
    return [
      for (var i = 0; i < days.length; i += 7)
        () {
          final week = days.skip(i).take(7).map(read).nonNulls.toList();
          final sum = week.fold<double>(0, (a, b) => a + b);
          return (date: days[i].date, value: week.isEmpty ? null : sum / (average ? week.length : 1));
        }(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget card(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.text.titleLarge),
            gap4,
            child,
          ],
        ),
      ),
    );
    Widget none() => Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(t.noData, style: muted(context)),
    );
    return Scaffold(
      appBar: AppBar(title: Text(t.metrics)),
      floatingActionButton: FloatingActionButton.extended(onPressed: _addWeight, icon: const Icon(Icons.add), label: Text(t.recordWeight)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<int>(
                showSelectedIcon: false,
                segments: [
                  for (final d in const [7, 30, 90]) ButtonSegment(value: d, label: Text(t.days(d))),
                ],
                selected: {_days},
                onSelectionChanged: (s) => setState(() => _days = s.first),
              ),
            ),
          ),
          Expanded(
            child: LoadView(
              on: _days,
              load: () async => Metrics((await session.api.get('metrics', {'days': _days})).map),
              builder: (context, m, _) {
                final weekly = m.daily.length > 31;
                final steps = _series(m.daily, (d) => d.steps, average: true);
                final water = _series(m.daily, (d) => d.water, average: true);
                final workouts = _series(m.daily, (d) => d.workouts);
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  children: [
                    card(
                      t.weight,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            [
                              if (m.currentKg != null) t.now('${context.decimal(m.currentKg!)} kg'),
                              if (m.targetKg != null) t.target('${context.decimal(m.targetKg!)} kg'),
                              if (m.changeKg != null && m.changeKg != 0)
                                t.change('${m.changeKg! > 0 ? '+' : ''}${context.decimal(m.changeKg!)} kg'),
                            ].join(' · '),
                            style: muted(context),
                          ),
                          gap8,
                          m.weights.isEmpty
                              ? none()
                              : TimeChart(
                                  line: true,
                                  target: m.targetKg,
                                  unit: (v) => '${context.decimal(v)} kg',
                                  points: [for (final w in m.weights) (date: w.date, value: w.kg)],
                                ),
                        ],
                      ),
                    ),
                    card(
                      t.workoutsCompleted,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            [
                              t.workoutCount(m.workouts),
                              t.minutes(m.minutes),
                              if (m.completion != null) t.planCompletion(m.completion!),
                            ].join(' · '),
                            style: muted(context),
                          ),
                          gap8,
                          m.workouts == 0 ? none() : TimeChart(points: workouts, unit: (v) => t.workoutCount(v.round())),
                        ],
                      ),
                    ),
                    card(
                      weekly ? t.stepsAverage : t.steps,
                      steps.every((p) => p.value == null)
                          ? none()
                          : TimeChart(points: steps, unit: (v) => t.stepCount(context.number(v.round()))),
                    ),
                    card(
                      weekly ? t.waterAverage : t.waterIntake,
                      water.every((p) => (p.value ?? 0) == 0)
                          ? none()
                          : TimeChart(points: water, unit: (v) => t.ml(context.number(v.round()))),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
