import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'blogs.dart';
import 'community.dart';
import 'diet.dart';
import 'history.dart';
import 'metrics.dart';
import 'onboarding.dart';
import 'reminders.dart';
import 'settings.dart';
import 'workouts.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget row(IconData icon, String label, VoidCallback onTap) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(icon, color: Palette.gold),
      title: Text(label, style: context.text.bodyLarge),
      trailing: const Icon(Icons.chevron_right, color: Palette.muted),
      onTap: onTap,
    );
    return Scaffold(
      appBar: AppBar(title: Text(t.tabProfile)),
      body: RefreshIndicator(
        onRefresh: () => context.attempt(() async {
          await session.refreshUser();
          return null;
        }),
        child: ListView(
          padding: pagePadding,
          children: [
            ListenableBuilder(listenable: session, builder: (context, _) => const _Header()),
            gap16,
            row(Icons.insights, t.metrics, () => context.go(const MetricsScreen())),
            row(Icons.assignment_outlined, t.assignedWorkoutDiet, () => context.go(const AssignedScreen())),
            row(Icons.favorite_border, t.favorites, () => context.go(const FavoritesScreen())),
            row(Icons.bookmark_border, t.postBookmarks, () => context.go(const BookmarksScreen())),
            row(Icons.history, t.workoutHistory, () => context.go(const WorkoutHistoryScreen())),
            row(Icons.fitness_center, t.exerciseHistory, () => context.go(const ExerciseHistoryScreen())),
            row(Icons.alarm, t.dailyReminders, () => context.go(const RemindersScreen())),
            row(Icons.article_outlined, t.blogs, () => context.go(const BlogsScreen())),
            row(Icons.settings_outlined, t.settings, () => context.go(const SettingsScreen())),
            row(Icons.info_outline, t.aboutApp, () => context.go(const AboutScreen())),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: const Icon(Icons.logout, color: Palette.red),
              title: Text(t.logout, style: context.text.bodyLarge),
              onTap: () async {
                if (await context.confirm(t.logoutAsk, yes: t.logout)) await session.signOut();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final user = session.user;
    if (user == null) return const SizedBox.shrink();
    final p = user.profile;
    Widget fact(String value, String label) => Expanded(
      child: Column(
        children: [
          FittedBox(child: Text(value, style: context.text.titleLarge)),
          Text(label, style: context.text.bodySmall!.copyWith(color: Palette.silver)),
        ],
      ),
    );
    return Panel(
      child: Column(
        children: [
          Row(
            children: [
              Avatar(user.photoUrl, size: 72),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: context.text.headlineSmall),
                    if (p.goal != null) Text(p.goal!.name, style: muted(context)),
                  ],
                ),
              ),
              IconButton(
                tooltip: t.editProfile,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.go(const EditProfileScreen()),
              ),
            ],
          ),
          gap16,
          Row(
            spacing: 8,
            children: [
              fact(p.weightKg == null ? '–' : '${context.decimal(p.weightKg!)} kg', t.weight),
              fact(p.heightCm == null ? '–' : '${context.decimal(p.heightCm!)} cm', t.height),
              fact(p.age == null ? '–' : '${p.age}', t.age),
            ],
          ),
        ],
      ),
    );
  }
}

class AssignedScreen extends StatelessWidget {
  const AssignedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.assignedWorkoutDiet)),
      body: LoadView(
        load: () async {
          final results = await Future.wait([session.api.get('workouts/assigned'), session.api.get('diets/assigned')]);
          return (results[0].data == null ? null : Workout(results[0].map), results[1].data == null ? null : Diet(results[1].map));
        },
        builder: (context, data, _) => ListView(
          padding: pagePadding,
          children: [
            SectionTitle(t.assignedWorkout),
            data.$1 == null ? Text(t.noAssignedWorkout, style: muted(context)) : WorkoutCard(data.$1!),
            SectionTitle(t.assignedDiet),
            data.$2 == null ? Text(t.noAssignedDiet, style: muted(context)) : DietCard(data.$2!),
          ],
        ),
      ),
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.favorites)),
      body: LoadView(
        load: () async => (await session.api.get('favorites')).map,
        builder: (context, data, _) {
          final workouts = [for (final w in data['workouts'] as List) Workout(w as Map<String, dynamic>)];
          final diets = [for (final d in data['diets'] as List) Diet(d as Map<String, dynamic>)];
          if (workouts.isEmpty && diets.isEmpty) {
            return ListView(
              children: [EmptyView(icon: Icons.favorite_border, title: t.noFavorites, text: t.noFavoritesText)],
            );
          }
          return ListView(
            padding: pagePadding,
            children: [
              if (workouts.isNotEmpty) SectionTitle(t.workouts),
              for (final w in workouts) Padding(padding: const EdgeInsets.only(bottom: 12), child: WorkoutCard(w)),
              if (diets.isNotEmpty) SectionTitle(t.diets),
              for (final d in diets) Padding(padding: const EdgeInsets.only(bottom: 12), child: DietCard(d)),
            ],
          );
        },
      ),
    );
  }
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _p = session.user!.profile;
  late final _name = TextEditingController(text: session.user!.name);
  late final _height = TextEditingController(text: _text(_p.heightCm));
  late final _weight = TextEditingController(text: _text(_p.weightKg));
  late final _target = TextEditingController(text: _text(_p.targetKg));
  late Object? _gender = _p.gender?.value;
  late DateTime? _birth = _p.birthDate;
  late int? _goal = _p.goal?.id;
  late Object? _activity = _p.activity?.value;
  late Object? _experience = _p.experience?.value;
  late Set<int> _days = _p.days.toSet();

  static String _text(double? v) => v == null ? '' : v.toString().replaceAll(RegExp(r'\.0$'), '');

  @override
  void dispose() {
    for (final c in [_name, _height, _weight, _target]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _photo() async {
    final t = context.t;
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(t.choosePhoto),
              onTap: () => Navigator.pop(c, 'gallery'),
            ),
            ListTile(leading: const Icon(Icons.photo_camera_outlined), title: Text(t.takePhoto), onTap: () => Navigator.pop(c, 'camera')),
            if (session.user!.photoUrl != null)
              ListTile(leading: const Icon(Icons.delete_outline), title: Text(t.removePhoto), onTap: () => Navigator.pop(c, 'remove')),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    await context.attempt(() async {
      if (choice == 'remove') {
        final result = await session.api.delete('profile/photo');
        await session.setUser(AppUser(result.map));
        return result.message;
      }
      final file = await ImagePicker().pickImage(
        source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 88,
      );
      if (file == null) return null;
      final result = await session.api.upload('profile/photo', 'photo', File(file.path));
      await session.setUser(AppUser(result.map));
      return result.message;
    });
  }

  Future<void> _save() async {
    final saved = await context.attempt(() async {
      final result = await session.api.put('profile', {
        'name': _name.text.trim(),
        // Only what has a value, so an unfinished profile can still be changed.
        'gender': ?_gender,
        'date_of_birth': ?(_birth == null ? null : isoDay(_birth!)),
        'height_cm': ?readNumber(_height.text),
        if (readNumber(_weight.text) != _p.weightKg) 'weight_kg': ?readNumber(_weight.text),
        'target_weight_kg': readNumber(_target.text),
        'fitness_goal_id': ?_goal,
        'activity_level': ?_activity,
        'workout_experience': ?_experience,
        if (_days.isNotEmpty) 'preferred_workout_days': _days.toList()..sort(),
      });
      await session.setUser(AppUser(result.map));
      return result.message;
    });
    if (!saved || !mounted) return;
    session.changed();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget select<T extends Object>(String label, T? value, Map<T, String> options, ValueChanged<T?> onChanged) => Padding(
      padding: const EdgeInsets.only(top: 16),
      child: DropdownButtonFormField<T>(
        initialValue: options.containsKey(value) ? value : null,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final e in options.entries)
            DropdownMenuItem(
              value: e.key,
              child: Text(e.value, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: (v) => setState(() => onChanged(v)),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(t.editProfile)),
      body: LoadView(
        load: () async {
          final (config, goals) = await (session.config(), session.api.get('goals')).wait;
          return (config, {for (final g in goals.list) Category(g).id: Category(g).name});
        },
        builder: (context, data, _) {
          Map<Object, String> options(String name) => {for (final o in data.$1.options(name)) o.value: o.label};
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: ListenableBuilder(listenable: session, builder: (_, _) => Avatar(session.user?.photoUrl, size: 104)),
              ),
              Center(
                child: TextButton(onPressed: _photo, child: Text(t.changePhoto)),
              ),
              gap8,
              TextField(
                controller: _name,
                maxLength: 120,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: t.fullName),
              ),
              gap8,
              OutlinedButton.icon(
                icon: const Icon(Icons.cake_outlined),
                label: Text(_birth == null ? t.birthDate : context.day(_birth!)),
                onPressed: () async {
                  final date = await pickBirthDate(context, _birth);
                  if (date != null) setState(() => _birth = date);
                },
              ),
              select<Object>(t.gender, _gender, options('genders'), (v) => _gender = v),
              gap16,
              NumberField(controller: _height, label: t.height, unit: 'cm'),
              gap16,
              NumberField(controller: _weight, label: t.currentWeight, unit: 'kg'),
              gap16,
              NumberField(controller: _target, label: t.targetWeight, unit: 'kg', helper: t.optional),
              select<int>(t.fitnessGoal, _goal, data.$2, (v) => _goal = v),
              select<Object>(t.activityLevel, _activity, options('activity_levels'), (v) => _activity = v),
              select<Object>(t.workoutExperience, _experience, options('workout_experience'), (v) => _experience = v),
              SectionTitle(t.workoutDays),
              WeekdayPicker(
                names: [for (var d = 1; d <= 7; d++) context.weekdayName(d, short: true)],
                selected: _days,
                onChanged: (d) => setState(() => _days = d),
              ),
              gap24,
              BusyButton(label: t.save, onPressed: _save),
            ],
          );
        },
      ),
    );
  }
}
