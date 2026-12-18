import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../core/auth.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../l10n/app_localizations.dart';

const gap4 = SizedBox(height: 4);
const gap8 = SizedBox(height: 8);
const gap12 = SizedBox(height: 12);
const gap16 = SizedBox(height: 16);
const gap24 = SizedBox(height: 24);
const pagePadding = EdgeInsets.fromLTRB(16, 8, 16, 24);

extension Shortcuts on BuildContext {
  AppLocalizations get t => AppLocalizations.of(this)!;
  TextTheme get text => Theme.of(this).textTheme;

  Future<T?> go<T>(Widget screen) => Navigator.of(this).push<T>(MaterialPageRoute(builder: (_) => screen));

  void say(String message) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// A sentence for any error, in the user's language.
  String explain(Object error) => switch (error) {
    ApiException(code: 'offline') => t.errorOffline,
    ApiException(code: 'timeout') => t.errorTimeout,
    ApiException(code: 'blocked') => t.errorBlocked,
    ApiException(code: 'validation_failed', :final fields) when fields.isNotEmpty =>
      ApiException('validation_failed', '', fields).field(fields.keys.first) ?? t.errorUnknown,
    ApiException(:final message) when message.isNotEmpty => message,
    AuthException(:final problem) => switch (problem) {
      AuthProblem.wrongPassword => t.authWrongPassword,
      AuthProblem.emailInUse => t.authEmailInUse,
      AuthProblem.weakPassword => t.authWeakPassword,
      AuthProblem.badEmail => t.authBadEmail,
      AuthProblem.tooMany => t.authTooMany,
      AuthProblem.offline => t.errorOffline,
      AuthProblem.otherMethod => t.authOtherMethod,
      AuthProblem.cancelled || AuthProblem.unknown => t.authFailed,
    },
    _ => t.errorUnknown,
  };

  /// Run something and tell the user how it went. Returns whether it worked.
  Future<bool> attempt(Future<String?> Function() action) async {
    try {
      final message = await action();
      if (mounted && message != null && message.isNotEmpty) say(message);
      return true;
    } catch (e) {
      final cancelled = e is AuthException && e.problem == AuthProblem.cancelled;
      if (mounted && !cancelled) say(explain(e));
      return false;
    }
  }

  Future<bool> confirm(String title, {String? text, required String yes, bool danger = true}) async =>
      await showDialog<bool>(
        context: this,
        builder: (c) => AlertDialog(
          title: Text(title),
          content: text == null ? null : Text(text),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(t.cancel)),
            TextButton(
              style: danger ? TextButton.styleFrom(foregroundColor: Palette.red) : null,
              onPressed: () => Navigator.pop(c, true),
              child: Text(yes),
            ),
          ],
        ),
      ) ??
      false;
}

TextStyle muted(BuildContext context) => context.text.bodyMedium!.copyWith(color: Palette.silver);

/// REVON in metal and FIT AI in glowing gold, until the owner's logo is in the app.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontFamily: condensed, fontSize: size, fontWeight: FontWeight.w700, height: .9);
    return Semantics(
      label: 'Revon Fit AI',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ShaderMask(
            shaderCallback: (r) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white, Color(0xFFB9BDC5), Color(0xFFF4F5F7), Color(0xFF8F939C)],
              stops: [.1, .48, .52, .95],
            ).createShader(r),
            child: Text('REVON', style: style.copyWith(color: Colors.white)),
          ),
          Text(
            'FIT AI',
            style: style.copyWith(
              color: Palette.gold,
              shadows: [Shadow(color: Palette.gold.withValues(alpha: .6), blurRadius: size * .45)],
            ),
          ),
        ],
      ),
    );
  }
}

/// A card that can be tapped.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(16), this.color});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final Color? color;

  @override
  Widget build(BuildContext context) => Material(
    color: color ?? Palette.card,
    borderRadius: BorderRadius.circular(14),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Row(
      children: [
        Expanded(child: Text(text, style: context.text.titleLarge)),
        if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
      ],
    ),
  );
}

class NetImage extends StatelessWidget {
  const NetImage(this.url, {super.key, this.icon = Icons.image_outlined, this.width, this.height, this.radius = 12});

  final String? url;
  final IconData icon;
  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final empty = Container(
      width: width,
      height: height,
      color: Palette.raised,
      alignment: Alignment.center,
      child: Icon(icon, color: Palette.muted, size: ((height ?? 80) * .4).clamp(20, 56)),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: safeMediaUri(url) == null
          ? empty
          : CachedNetworkImage(
              imageUrl: safeMediaUri(url).toString(),
              width: width,
              height: height,
              fit: BoxFit.cover,
              placeholder: (_, _) => empty,
              errorWidget: (_, _, _) => empty,
            ),
    );
  }
}

/// Reject untrusted schemes and embedded credentials in media links.
Uri? safeMediaUri(String? value) {
  if (value == null) return null;
  final uri = Uri.tryParse(value.trim());
  if (uri == null || uri.scheme != 'https' || uri.host.isEmpty || uri.userInfo.isNotEmpty || uri.hasFragment) return null;
  return uri;
}

class Avatar extends StatelessWidget {
  const Avatar(this.url, {super.key, this.size = 44});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) => NetImage(url, icon: Icons.person_outline, width: size, height: size, radius: size / 2);
}

/// A button that shows progress and cannot be pressed twice.
class BusyButton extends StatefulWidget {
  const BusyButton({super.key, required this.label, required this.onPressed, this.icon, this.outlined = false, this.expand = true});

  final String label;
  final Future<void> Function()? onPressed;
  final Widget? icon;
  final bool outlined;
  final bool expand;

  @override
  State<BusyButton> createState() => _BusyButtonState();
}

class _BusyButtonState extends State<BusyButton> {
  bool _busy = false;

  Future<void> _press() async {
    setState(() => _busy = true);
    try {
      await widget.onPressed!();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final child = _busy
        ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[widget.icon!, const SizedBox(width: 10)],
              Flexible(child: Text(widget.label, textAlign: TextAlign.center)),
            ],
          );
    final press = _busy || widget.onPressed == null ? null : _press;
    final button = widget.outlined ? OutlinedButton(onPressed: press, child: child) : FilledButton(onPressed: press, child: child);
    return widget.expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.icon, required this.title, this.text, this.action});

  final IconData icon;
  final String title;
  final String? text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44, color: Palette.muted),
          gap12,
          Text(title, style: context.text.titleMedium, textAlign: TextAlign.center),
          if (text != null) ...[gap4, Text(text!, style: muted(context), textAlign: TextAlign.center)],
          if (action != null) ...[gap16, action!],
        ],
      ),
    ),
  );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.retry});

  final Object error;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) => EmptyView(
    icon: Icons.cloud_off_outlined,
    title: context.explain(error),
    action: OutlinedButton(onPressed: retry, child: Text(context.t.tryAgain)),
  );
}

/// Loads something, then shows it, with pull to refresh and a retry after errors.
/// Loads again by itself when [Session.revision] goes up.
class LoadView<T> extends StatefulWidget {
  const LoadView({super.key, required this.load, required this.builder, this.on, this.refresh = true});

  final Future<T> Function() load;

  /// Loads again when this changes, and keeps showing the old data until then.
  final Object? on;

  /// Off when the content has its own pull to refresh.
  final bool refresh;

  /// Must return something scrollable, so pull to refresh works.
  final Widget Function(BuildContext context, T data, Future<void> Function() reload) builder;

  @override
  State<LoadView<T>> createState() => _LoadViewState<T>();
}

class _LoadViewState<T> extends State<LoadView<T>> {
  T? _data;
  Object? _error;
  int _run = 0;
  int? _epoch;

  @override
  void initState() {
    super.initState();
    _load();
    session.revision.addListener(_load);
  }

  @override
  void didUpdateWidget(LoadView<T> old) {
    super.didUpdateWidget(old);
    if (old.on != widget.on) _load();
  }

  @override
  void dispose() {
    _run++;
    session.revision.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final run = ++_run;
    final epoch = session.generation;
    if (_epoch != epoch) {
      final hadAccount = _epoch != null;
      _epoch = epoch;
      if (hadAccount && mounted) {
        setState(() {
          _data = null;
          _error = null;
        });
      } else {
        _data = null;
        _error = null;
      }
    }
    try {
      final data = await widget.load();
      if (mounted && run == _run && session.generation == epoch) {
        setState(() {
          _data = data;
          _error = null;
        });
      }
    } catch (e) {
      if (!mounted || run != _run || session.generation != epoch) return;
      // Keep showing what we have when only a refresh failed.
      _data == null ? setState(() => _error = e) : context.say(context.explain(e));
    }
  }

  void _retry() {
    setState(() {
      _data = null;
      _error = null;
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_data case final data?) {
      try {
        final child = widget.builder(context, data, _load);
        return widget.refresh ? RefreshIndicator(onRefresh: _load, child: child) : child;
      } catch (error) {
        return ErrorView(error: error, retry: _retry);
      }
    }
    if (_error case final error?) return ErrorView(error: error, retry: _retry);
    return const Center(child: CircularProgressIndicator());
  }
}

/// A long list from the API that loads page after page while scrolling.
class PagedList extends StatefulWidget {
  const PagedList({
    super.key,
    required this.path,
    this.query = const {},
    required this.item,
    required this.empty,
    this.header = const [],
    this.grid = false,
    this.padding = pagePadding,
    this.onLoaded,
  });

  final String path;
  final Map<String, Object?> query;

  /// `replace(null)` removes the entry, `replace(json)` updates it without loading again.
  final Widget Function(BuildContext context, Json json, void Function(Json?) replace) item;
  final Widget empty;
  final List<Widget> header;
  final bool grid;
  final EdgeInsets padding;
  final void Function(ApiResult)? onLoaded;

  @override
  State<PagedList> createState() => _PagedListState();
}

class _PagedListState extends State<PagedList> {
  final _items = <Json>[];
  int _page = 0;
  int _last = 1;
  int _run = 0;
  bool _loading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _refresh();
    session.revision.addListener(_refresh);
  }

  @override
  void dispose() {
    _run++;
    session.revision.removeListener(_refresh);
    super.dispose();
  }

  @override
  void didUpdateWidget(PagedList old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path || '${old.query}' != '${widget.query}') {
      _run++;
      _loading = false;
      _page = 0;
      _items.clear();
      _refresh();
    }
  }

  Future<void> _refresh() {
    _run++;
    _page = 0;
    _last = 1;
    _loading = false;
    _items.clear();
    return _next();
  }

  Future<void> _next() async {
    if (_loading || _page >= _last) return;
    final run = ++_run;
    final epoch = session.generation;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await session.api.get(widget.path, {...widget.query, 'page': _page + 1});
      if (!mounted || run != _run || session.generation != epoch) return;
      setState(() {
        if (_page == 0) _items.clear();
        _items.addAll(result.list);
        _page++;
        _last = result.lastPage;
        _loading = false;
      });
      widget.onLoaded?.call(result);
    } catch (e) {
      if (!mounted || run != _run || session.generation != epoch) return;
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  Widget _build(BuildContext context, int i) {
    if (i >= _items.length - 4 && !_loading && _error == null && _page < _last) {
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _next() : null);
    }
    final id = _items[i]['id'];
    try {
      return KeyedSubtree(
        key: ValueKey(id),
        child: widget.item(context, _items[i], (json) {
          final at = _items.indexWhere((e) => e['id'] == id);
          if (at >= 0 && mounted) setState(() => json == null ? _items.removeAt(at) : _items[at] = json);
        }),
      );
    } catch (error) {
      return ErrorView(error: error, retry: _refresh);
    }
  }

  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: _refresh,
    child: CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        for (final h in widget.header) SliverToBoxAdapter(child: h),
        SliverPadding(
          padding: widget.padding,
          sliver: widget.grid
              ? SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 196 + MediaQuery.textScalerOf(context).scale(66),
                  ),
                  itemCount: _items.length,
                  itemBuilder: _build,
                )
              : SliverList.separated(itemCount: _items.length, itemBuilder: _build, separatorBuilder: (_, _) => gap12),
        ),
        if (_loading)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          )
        else if (_error != null)
          SliverToBoxAdapter(
            child: ErrorView(error: _error!, retry: _next),
          )
        else if (_items.isEmpty)
          SliverToBoxAdapter(child: widget.empty),
      ],
    ),
  );
}

/// A row of filters that scrolls sideways. `null` is "All".
class FilterChips extends StatelessWidget {
  const FilterChips({super.key, required this.options, required this.selected, required this.onChanged});

  final Map<int, String> options;
  final int? selected;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      spacing: 8,
      children: [
        ChoiceChip(label: Text(context.t.all), selected: selected == null, onSelected: (_) => onChanged(null)),
        for (final e in options.entries) ChoiceChip(label: Text(e.value), selected: selected == e.key, onSelected: (_) => onChanged(e.key)),
      ],
    ),
  );
}

/// Waits until typing stops before searching.
class SearchField extends StatefulWidget {
  const SearchField({super.key, required this.hint, required this.onChanged, this.autofocus = false});

  final String hint;
  final ValueChanged<String> onChanged;
  final bool autofocus;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final _controller = TextEditingController();
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _typed(String value) {
    setState(() {});
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 400), () => widget.onChanged(value.trim()));
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    autofocus: widget.autofocus,
    textInputAction: TextInputAction.search,
    onChanged: _typed,
    decoration: InputDecoration(
      hintText: widget.hint,
      prefixIcon: const Icon(Icons.search),
      suffixIcon: _controller.text.isEmpty
          ? null
          : IconButton(
              tooltip: context.t.clear,
              icon: const Icon(Icons.close),
              onPressed: () {
                _controller.clear();
                _typed('');
              },
            ),
    ),
  );
}

/// One choice out of a few, as large tappable rows.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({super.key, required this.title, this.subtitle, required this.selected, required this.onTap});

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: Palette.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? Palette.gold : Palette.line, width: selected ? 2 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.text.titleMedium),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(subtitle!, style: context.text.bodySmall!.copyWith(color: Palette.silver)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(selected ? Icons.check_circle : Icons.circle_outlined, color: selected ? Palette.gold : Palette.muted),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Seven buttons, Monday to Sunday.
class WeekdayPicker extends StatelessWidget {
  const WeekdayPicker({super.key, required this.names, required this.selected, required this.onChanged});

  final List<String> names;
  final Set<int> selected;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 0,
    children: [
      for (var d = 1; d <= 7; d++)
        FilterChip(
          label: Text(names[d - 1], style: selected.contains(d) ? const TextStyle(color: Palette.ink) : null),
          selected: selected.contains(d),
          onSelected: (on) => onChanged(on ? {...selected, d} : ({...selected}..remove(d))),
        ),
    ],
  );
}

/// Small facts in a row: 30 min · Beginner · 3 days a week.
class Facts extends StatelessWidget {
  const Facts(this.items, {super.key});

  final List<(IconData, String)> items;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 14,
    runSpacing: 4,
    children: [
      for (final (icon, label) in items)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: Palette.gold),
            const SizedBox(width: 5),
            Flexible(
              child: Text(label, style: context.text.bodySmall!.copyWith(color: Palette.silver)),
            ),
          ],
        ),
    ],
  );
}
