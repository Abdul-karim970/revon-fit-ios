import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../widgets/common.dart';
import 'diet.dart';
import 'exercises.dart';
import 'workouts.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _term = '';

  List<Json> _matches(Json found, String key) {
    final value = found[key];
    if (value is! List || value.any((item) => item is! Json)) {
      throw const ApiException('invalid_response');
    }
    return value.cast<Json>();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.search)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SearchField(hint: t.searchHint, autofocus: true, onChanged: (v) => setState(() => _term = v)),
            ),
            Expanded(
              child: _term.length < 2
                  ? EmptyView(icon: Icons.search, title: t.searchStart)
                  : LoadView(
                      key: ValueKey(_term),
                      load: () async {
                        final found = (await session.api.get('search', {'q': _term})).map;
                        return (
                          exercises: [for (final e in _matches(found, 'exercises')) Exercise(e)],
                          workouts: [for (final w in _matches(found, 'workouts')) Workout(w)],
                          diets: [for (final d in _matches(found, 'diets')) Diet(d)],
                        );
                      },
                      builder: (context, found, _) {
                        final exercises = found.exercises;
                        final workouts = found.workouts;
                        final diets = found.diets;
                        if (exercises.isEmpty && workouts.isEmpty && diets.isEmpty) {
                          return ListView(
                            children: [EmptyView(icon: Icons.search_off, title: t.nothingFound)],
                          );
                        }
                        Widget spaced(Widget w) => Padding(padding: const EdgeInsets.only(bottom: 12), child: w);
                        return ListView(
                          padding: pagePadding,
                          children: [
                            if (workouts.isNotEmpty) SectionTitle(t.workouts),
                            for (final w in workouts) spaced(WorkoutCard(w)),
                            if (exercises.isNotEmpty) SectionTitle(t.exercises),
                            for (final e in exercises) spaced(ExerciseCard(e)),
                            if (diets.isNotEmpty) SectionTitle(t.diets),
                            for (final d in diets) spaced(DietCard(d)),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
