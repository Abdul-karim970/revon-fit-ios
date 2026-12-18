import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'workouts.dart';

class DietCard extends StatelessWidget {
  const DietCard(this.diet, {super.key});

  final Diet diet;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Panel(
      padding: const EdgeInsets.all(12),
      onTap: () => context.go(DietScreen(id: diet.id, title: diet.name)),
      child: Row(
        children: [
          NetImage(diet.imageUrl, icon: Icons.restaurant, width: 84, height: 84),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(diet.name, style: context.text.titleMedium),
                Text(diet.category.name, style: context.text.bodySmall!.copyWith(color: Palette.silver)),
                gap4,
                Facts([(Icons.local_fire_department_outlined, t.kcalPerDay(context.number(diet.nutrition.calories.round())))]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DietTab extends StatefulWidget {
  const DietTab({super.key});

  @override
  State<DietTab> createState() => _DietTabState();
}

class _DietTabState extends State<DietTab> {
  String _term = '';
  int? _category;
  bool _featured = false;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.tabDiet)),
      body: LoadView(
        refresh: false,
        load: () async => (await session.api.get('diet-categories')).list,
        builder: (context, categories, _) => PagedList(
          path: 'diets',
          query: {'q': _term, 'category_id': _category, 'featured': _featured ? 1 : null},
          header: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: SearchField(hint: t.searchDiets, onChanged: (v) => setState(() => _term = v)),
            ),
            FilterChips(
              // -1 stands for "featured", next to the real categories.
              options: {-1: t.featured, for (final c in categories) Category(c).id: Category(c).name},
              selected: _featured ? -1 : _category,
              onChanged: (v) => setState(() {
                _featured = v == -1;
                _category = v == -1 ? null : v;
              }),
            ),
          ],
          item: (_, json, _) => DietCard(Diet(json)),
          empty: EmptyView(icon: Icons.restaurant, title: t.noDiets),
        ),
      ),
    );
  }
}

class DietScreen extends StatelessWidget {
  const DietScreen({super.key, required this.id, required this.title});

  final int id;
  final String title;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: LoadView(
      load: () async {
        final result = await session.api.get('diets/$id');
        final notice = result.meta['disclaimer'];
        return (Diet(result.map), notice is String && notice.trim().isNotEmpty ? notice.trim() : null);
      },
      builder: (context, data, _) => _DietDetails(diet: data.$1, disclaimer: data.$2),
    ),
  );
}

class _DietDetails extends StatefulWidget {
  const _DietDetails({required this.diet, required this.disclaimer});

  final Diet diet;
  final String? disclaimer;

  @override
  State<_DietDetails> createState() => _DietDetailsState();
}

class _DietDetailsState extends State<_DietDetails> {
  Future<void> _toggle(Meal meal) async {
    final path = 'meals/${meal.id}/complete';
    final done = !meal.done;
    setState(() => meal.done = done);
    final worked = await context.attempt(() async {
      done ? await session.api.put(path) : await session.api.delete(path);
      return null;
    });
    if (!worked && mounted) setState(() => meal.done = !done);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final diet = widget.diet;
    return ListView(
      padding: pagePadding,
      children: [
        NetImage(diet.imageUrl, icon: Icons.restaurant, height: 180, radius: 14),
        gap12,
        Row(
          children: [
            Expanded(child: Text(diet.category.name, style: muted(context))),
            FavoriteButton(type: 'diets', id: diet.id, initial: diet.isFavorite),
          ],
        ),
        Text(diet.description, style: context.text.bodyLarge),
        SectionTitle(t.totalPerDay),
        NutritionRow(diet.nutrition),
        SectionTitle(t.meals),
        if (diet.meals.isEmpty) Text(t.noMeals, style: muted(context)),
        for (final meal in diet.meals)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _MealCard(meal: meal, onToggle: () => _toggle(meal)),
          ),
        gap12,
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, size: 18, color: Palette.silver),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.disclaimer ?? (Localizations.localeOf(context).languageCode == 'es'
                    ? 'Esta información es para bienestar general y no sustituye el consejo de un profesional de salud.'
                    : 'This information is for general wellness and does not replace advice from a health professional.'),
                style: context.text.bodySmall!.copyWith(color: Palette.silver),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class NutritionRow extends StatelessWidget {
  const NutritionRow(this.nutrition, {super.key});

  final Nutrition nutrition;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget cell(String value, String label) => Expanded(
      child: Column(
        children: [
          FittedBox(child: Text(value, style: context.text.titleLarge)),
          FittedBox(child: Text(label, style: context.text.bodySmall!.copyWith(color: Palette.silver))),
        ],
      ),
    );
    String grams(double v) => '${context.decimal(v)} g';
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          cell(context.number(nutrition.calories.round()), t.calories),
          cell(grams(nutrition.protein), t.protein),
          cell(grams(nutrition.carbs), t.carbs),
          cell(grams(nutrition.fat), t.fat),
        ],
      ),
    );
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({required this.meal, required this.onToggle});

  final Meal meal;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final n = meal.nutrition;
    return Panel(
      padding: const EdgeInsets.fromLTRB(14, 8, 6, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (meal.imageUrl != null) ...[NetImage(meal.imageUrl, width: 56, height: 56), const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.type.label,
                      style: context.text.bodySmall!.copyWith(color: Palette.gold, fontWeight: FontWeight.w600),
                    ),
                    Text(meal.name, style: context.text.titleMedium),
                  ],
                ),
              ),
              IconButton(
                tooltip: meal.done ? t.markNotEaten : t.markEaten,
                iconSize: 30,
                icon: Icon(meal.done ? Icons.check_circle : Icons.circle_outlined, color: meal.done ? Palette.gold : Palette.muted),
                onPressed: onToggle,
              ),
            ],
          ),
          if (meal.description != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 8),
              child: Text(meal.description!, style: muted(context)),
            ),
          gap8,
          for (final food in meal.foods)
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 8),
              child: Row(
                children: [
                  if (food.imageUrl != null) ...[NetImage(food.imageUrl, width: 34, height: 34, radius: 8), const SizedBox(width: 10)],
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: food.name,
                        children: [
                          TextSpan(
                            text: '  ${food.serving}',
                            style: const TextStyle(color: Palette.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Text(t.kcal(context.number(food.nutrition.calories.round())), style: context.text.bodySmall),
                ],
              ),
            ),
          gap12,
          Text(
            t.mealTotals(context.number(n.calories.round()), context.decimal(n.protein), context.decimal(n.carbs), context.decimal(n.fat)),
            style: context.text.bodySmall!.copyWith(color: Palette.silver),
          ),
        ],
      ),
    );
  }
}
