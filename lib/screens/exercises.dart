import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

import '../core/models.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'chat.dart';
import 'onboarding.dart';

class ExerciseCard extends StatelessWidget {
  const ExerciseCard(this.exercise, {super.key, this.trailing});

  final Exercise exercise;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.all(12),
    onTap: () => context.go(ExerciseScreen(exercise: exercise)),
    child: Row(
      children: [
        NetImage(exercise.imageUrl, icon: Icons.fitness_center, width: 68, height: 68),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(exercise.name, style: context.text.titleMedium),
              gap4,
              Text(
                '${exercise.equipment.name} · ${exercise.difficulty.label}',
                style: context.text.bodySmall!.copyWith(color: Palette.silver),
              ),
            ],
          ),
        ),
        trailing ?? const Icon(Icons.chevron_right, color: Palette.muted),
      ],
    ),
  );
}

class ExerciseListScreen extends StatefulWidget {
  const ExerciseListScreen({super.key, required this.title, this.categoryId, this.equipmentId});

  final String title;
  final int? categoryId;
  final int? equipmentId;

  @override
  State<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends State<ExerciseListScreen> {
  String _term = '';

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: PagedList(
          path: 'exercises',
          query: {'category_id': widget.categoryId, 'equipment_id': widget.equipmentId, 'q': _term},
          header: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SearchField(hint: t.searchExercises, onChanged: (v) => setState(() => _term = v)),
            ),
          ],
          item: (_, json, _) => ExerciseCard(Exercise(json)),
          empty: EmptyView(icon: Icons.fitness_center, title: t.noExercises),
        ),
      ),
    );
  }
}

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key, required this.exercise});

  final Exercise exercise;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  bool _ai = false;

  @override
  void initState() {
    super.initState();
    session.config().then((c) => mounted ? setState(() => _ai = c.aiEnabled) : null).ignore();
  }

  Future<void> _log() async {
    final done = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _LogSheet(exercise: widget.exercise),
    );
    if (done == true && mounted) context.say(context.t.exerciseSaved);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final e = widget.exercise;
    return Scaffold(
      appBar: AppBar(title: Text(e.name)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: BusyButton(label: t.logExercise, icon: const Icon(Icons.check), onPressed: _log),
        ),
      ),
      body: ListView(
        padding: pagePadding,
        children: [
          ExerciseMedia(e),
          gap16,
          Facts([
            (Icons.accessibility_new, e.category.name),
            (Icons.fitness_center, e.equipment.name),
            (Icons.signal_cellular_alt, e.difficulty.label),
            if (e.sets != null && e.reps != null) (Icons.repeat, t.setsReps(e.sets!, e.reps!)),
            if (e.calories != null) (Icons.local_fire_department_outlined, t.kcal('${e.calories}')),
          ]),
          gap16,
          Text(e.description, style: context.text.bodyLarge),
          SectionTitle(t.instructions),
          Text(e.instructions, style: context.text.bodyLarge),
          if (_ai) ...[
            gap24,
            OutlinedButton.icon(
              icon: const Icon(Icons.auto_awesome, color: Palette.gold),
              label: Text(t.askAboutExercise),
              onPressed: () => context.go(ChatScreen(exercise: e)),
            ),
          ],
        ],
      ),
    );
  }
}

/// The exercise video, or its image. Links to other sites open outside the app.
class ExerciseMedia extends StatefulWidget {
  const ExerciseMedia(this.exercise, {super.key});

  final Exercise exercise;

  @override
  State<ExerciseMedia> createState() => _ExerciseMediaState();
}

class _ExerciseMediaState extends State<ExerciseMedia> {
  VideoPlayerController? _video;
  bool _failed = false;

  String? get _url => widget.exercise.videoUrl;
  bool get _playsHere => safeMediaUri(_url) != null &&
      RegExp(r'\.(mp4|webm|mov|m3u8)$', caseSensitive: false).hasMatch(safeMediaUri(_url)!.path);

  @override
  void didUpdateWidget(ExerciseMedia oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.exercise.videoUrl != widget.exercise.videoUrl) {
      _video?.dispose();
      _video = null;
      _failed = false;
    }
  }

  @override
  void dispose() {
    _video?.dispose();
    super.dispose();
  }

  Future<void> _play() async {
    final uri = safeMediaUri(_url);
    if (uri == null) {
      context.say(context.t.cannotOpenLink);
      return;
    }
    if (!_playsHere) {
      try {
        final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (!opened && mounted) context.say(context.t.cannotOpenLink);
      } catch (_) {
        if (mounted) context.say(context.t.cannotOpenLink);
      }
      return;
    }
    final video = VideoPlayerController.networkUrl(uri);
    final previous = _video;
    setState(() {
      _video = video;
      _failed = false;
    });
    await previous?.dispose();
    try {
      await video.initialize().timeout(const Duration(seconds: 20));
      if (!mounted || _video != video) {
        await video.dispose();
        return;
      }
      await video.setLooping(true);
      await video.play();
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted && _video == video) setState(() => _failed = true);
      await video.dispose();
      if (_video == video) _video = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final video = _video;
    if (video != null && !_failed) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: AspectRatio(
          aspectRatio: video.value.isInitialized ? video.value.aspectRatio : 16 / 10,
          child: ColoredBox(
            color: Colors.black,
            child: video.value.isInitialized
                ? GestureDetector(
                    onTap: () => setState(() => video.value.isPlaying ? video.pause() : video.play()),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        VideoPlayer(video),
                        if (!video.value.isPlaying) const Icon(Icons.play_circle_fill, size: 64, color: Palette.gold),
                        Align(alignment: Alignment.bottomCenter, child: VideoProgressIndicator(video, allowScrubbing: true)),
                      ],
                    ),
                  )
                : const Center(child: CircularProgressIndicator()),
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NetImage(widget.exercise.imageUrl, icon: Icons.fitness_center, height: 210, radius: 14),
        if (_url != null) ...[
          gap12,
          OutlinedButton.icon(
            icon: Icon(_playsHere ? Icons.play_arrow : Icons.open_in_new),
            label: Text(_failed ? context.t.videoFailed : context.t.watchVideo),
            onPressed: _play,
          ),
        ],
      ],
    );
  }
}

/// What was really done. Empty boxes are not saved.
class _LogSheet extends StatefulWidget {
  const _LogSheet({required this.exercise});

  final Exercise exercise;

  @override
  State<_LogSheet> createState() => _LogSheetState();
}

class _LogSheetState extends State<_LogSheet> {
  late final _sets = TextEditingController(text: widget.exercise.sets?.toString());
  final _reps = TextEditingController();
  final _weight = TextEditingController();
  final _minutes = TextEditingController();

  @override
  void dispose() {
    for (final c in [_sets, _reps, _weight, _minutes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final minutes = readNumber(_minutes.text);
    final sets = int.tryParse(_sets.text);
    final reps = int.tryParse(_reps.text);
    final weight = readNumber(_weight.text);
    if ((_sets.text.isNotEmpty && (sets == null || sets < 1 || sets > 100)) ||
        (_reps.text.isNotEmpty && (reps == null || reps < 1 || reps > 1000)) ||
        (_weight.text.isNotEmpty && (weight == null || weight < 0 || weight > 1000)) ||
        (_minutes.text.isNotEmpty && (minutes == null || minutes <= 0 || minutes > 600))) {
      context.say(context.t.errorUnknown);
      return;
    }
    final saved = await context.attempt(() async {
      await session.api.post('exercises/${widget.exercise.id}/complete', {
        'sets': sets,
        'reps': reps,
        'weight_kg': weight,
        'duration_seconds': minutes == null ? null : (minutes * 60).round(),
      });
      return null;
    });
    if (saved && mounted) Navigator.pop(context, true);
  }

  Widget _whole(TextEditingController c, String label) => TextField(
    controller: c,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: InputDecoration(labelText: label),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.whatDidYouDo, style: context.text.titleLarge),
            gap16,
            Row(
              spacing: 12,
              children: [
                Expanded(child: _whole(_sets, t.sets)),
                Expanded(child: _whole(_reps, t.reps)),
              ],
            ),
            gap12,
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: NumberField(controller: _weight, label: t.weight, unit: 'kg'),
                ),
                Expanded(
                  child: NumberField(controller: _minutes, label: t.time, unit: 'min'),
                ),
              ],
            ),
            gap24,
            BusyButton(label: t.save, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
