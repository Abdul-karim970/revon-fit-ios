import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

String describeDone(BuildContext context, DoneExercise e) {
  final t = context.t;
  return [
    if (e.sets != null) t.setsCount(e.sets!),
    if (e.reps != null) t.repsCount('${e.reps}'),
    if (e.weightKg != null) '${context.decimal(e.weightKg!)} kg',
    if (e.seconds != null) e.seconds! >= 60 ? t.minutes((e.seconds! / 60).round()) : t.seconds(e.seconds!),
  ].join(' · ');
}

class WorkoutHistoryScreen extends StatelessWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.workoutHistory)),
      body: PagedList(
        path: 'history/workouts',
        empty: EmptyView(icon: Icons.history, title: t.noHistory, text: t.noHistoryText),
        item: (context, json, _) {
          final w = DoneWorkout(json);
          return Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(w.name, style: context.text.titleMedium),
                gap4,
                Facts([
                  (Icons.event, context.day(w.day)),
                  if (w.minutes != null) (Icons.schedule, t.minutes(w.minutes!)),
                  if (w.calories != null) (Icons.local_fire_department_outlined, t.kcal('${w.calories}')),
                ]),
                for (final e in w.exercises)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: [
                        Expanded(child: Text(e.name)),
                        Expanded(
                          child: Text(
                            describeDone(context, e),
                            textAlign: TextAlign.end,
                            style: context.text.bodySmall!.copyWith(color: Palette.silver),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ExerciseHistoryScreen extends StatelessWidget {
  const ExerciseHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.exerciseHistory)),
      body: PagedList(
        path: 'history/exercises',
        empty: EmptyView(icon: Icons.history, title: t.noHistory, text: t.noHistoryText),
        item: (context, json, _) {
          final e = DoneExercise(json);
          final details = describeDone(context, e);
          return Panel(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.name, style: context.text.titleMedium),
                      if (details.isNotEmpty) Text(details, style: muted(context)),
                    ],
                  ),
                ),
                Text(context.shortDay(e.day), style: context.text.bodySmall!.copyWith(color: Palette.silver)),
              ],
            ),
          );
        },
      ),
    );
  }
}
