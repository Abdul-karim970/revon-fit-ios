import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../core/api.dart';
import '../core/format.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../features/community/safety.dart';
import '../widgets/common.dart';
import 'settings.dart';

Future<void> _safetyInfo(BuildContext context, {int? authorId}) async {
  await showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(authorId == null ? c.rulesTitle : c.reportTitle(ReportKind.user)),
      content: SingleChildScrollView(
        child: SelectableText(
          authorId == null
              ? c.rulesSummary
              : c.communityText(
                  'In-app user reporting is unavailable. For concerns about a name, photo or behavior, reference user ID $authorId when contacting support.',
                  'Las denuncias de usuarios no están disponibles en la aplicación. Para informar sobre un nombre, una foto o una conducta, indica el ID $authorId al contactar con soporte.',
                ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c), child: Text(MaterialLocalizations.of(c).closeButtonLabel)),
        TextButton(
          onPressed: () {
            Navigator.pop(c);
            context.go(const AboutScreen());
          },
          child: Text(c.communityText('Legal and support', 'Avisos legales y ayuda')),
        ),
      ],
    ),
  );
}

class CommunityTab extends StatelessWidget {
  const CommunityTab({super.key});

  Future<void> _write(BuildContext context) async {
    final posted = await context.go<bool>(const WritePostScreen());
    if (posted == true) session.changed();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.tabCommunity),
        actions: [IconButton(tooltip: context.rulesTitle, icon: const Icon(Icons.info_outline), onPressed: () => _safetyInfo(context))],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-community', // The tabs live side by side, so each button needs its own tag.
        onPressed: () => _write(context),
        icon: const Icon(Icons.edit_outlined),
        label: Text(t.newPost),
      ),
      body: PagedList(
        path: 'posts',
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        item: (_, json, replace) => PostCard(Post(json), onChanged: replace),
        empty: EmptyView(icon: Icons.forum_outlined, title: t.noPosts, text: t.noPostsText),
      ),
    );
  }
}

class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.t.postBookmarks)),
    body: PagedList(
      path: 'posts/bookmarks',
      item: (_, json, replace) => PostCard(Post(json), onChanged: replace),
      empty: EmptyView(icon: Icons.bookmark_border, title: context.t.noBookmarks),
    ),
  );
}

class WritePostScreen extends StatefulWidget {
  const WritePostScreen({super.key});

  @override
  State<WritePostScreen> createState() => _WritePostScreenState();
}

class _WritePostScreenState extends State<WritePostScreen> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    if (!await CommunityActions.current.allowPublication(context) || !mounted) return;
    final sent = await context.attempt(() async => (await session.api.post('posts', {'body': _text.text.trim()})).message);
    if (sent && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.t.newPost)),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: TextField(
                controller: _text,
                autofocus: true,
                expands: true,
                maxLines: null,
                maxLength: 3000,
                textAlignVertical: TextAlignVertical.top,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(hintText: context.t.postHint),
              ),
            ),
            gap12,
            BusyButton(label: context.t.publish, onPressed: _text.text.trim().isEmpty ? null : _post),
          ],
        ),
      ),
    ),
  );
}

/// Report, block or delete, depending on who wrote it.
class PersonMenu extends StatelessWidget {
  const PersonMenu({super.key, required this.author, required this.kind, required this.contentId, required this.onDelete});

  final Author author;
  final ReportKind kind;
  final int contentId;
  final Future<void> Function() onDelete;

  Future<void> _report(BuildContext context, ReportKind target) async {
    final actions = CommunityActions.current;
    final generation = actions.epoch;
    if (target == ReportKind.user && CommunityActions.submitUserReport == null) {
      await _safetyInfo(context, authorId: author.id);
      return;
    }
    final t = context.t;
    final reasons = await actions.reasons(Localizations.localeOf(context).languageCode == 'es');
    if (!context.mounted || !actions.active(generation)) return;
    final reason = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(t.reportWhy, style: c.text.titleLarge),
              ),
              for (final o in reasons.entries) ListTile(title: Text(o.value), onTap: () => Navigator.pop(c, o.key)),
            ],
          ),
        ),
      ),
    );
    if (reason == null || !context.mounted || !actions.active(generation)) return;
    if (!await context.confirm(context.reportTitle(target), text: reasons[reason], yes: t.report, danger: false)) return;
    if (!context.mounted || !actions.active(generation)) return;
    await actions.report(context, target, target == ReportKind.user ? author.id : contentId, reason);
  }

  Future<void> _block(BuildContext context) async {
    final t = context.t;
    final actions = CommunityActions.current;
    final generation = actions.epoch;
    if (!await context.confirm(t.blockPerson(author.name), text: t.blockText, yes: t.block) || !context.mounted) return;
    if (!actions.active(generation)) return;
    await context.attempt(() async {
      await actions.block(author.id);
      return null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return PopupMenuButton<VoidCallback>(
      tooltip: t.more,
      icon: const Icon(Icons.more_vert, color: Palette.silver),
      onSelected: (run) => run(),
      itemBuilder: (_) => author.isMe
          ? [PopupMenuItem(value: onDelete, child: Text(t.delete))]
          : [
              PopupMenuItem(value: () => _report(context, kind), child: Text(context.reportTitle(kind))),
              PopupMenuItem(value: () => _report(context, ReportKind.user), child: Text(context.reportTitle(ReportKind.user))),
              PopupMenuItem(value: () => _block(context), child: Text(t.blockPerson(author.name))),
            ],
    );
  }
}

class PostCard extends StatelessWidget {
  const PostCard(this.post, {super.key, required this.onChanged, this.full = false});

  final Post post;
  final void Function(Json?) onChanged;

  /// On its own page the whole text is shown and the card is not a link.
  final bool full;

  Future<void> _set(BuildContext context, String what, bool on) => context.attempt(() async {
    final path = 'posts/${post.id}/$what';
    final result = on ? await session.api.put(path) : await session.api.delete(path);
    onChanged(result.map);
    return null;
  });

  Future<void> _share(BuildContext context) async {
    await context.attempt(() async {
      final actions = CommunityActions.current;
      final generation = actions.epoch;
      final current = Post((await session.api.get('posts/${post.id}')).map);
      if (!context.mounted || !actions.active(generation) || actions.hides(current.author.id)) return null;
      final box = context.findRenderObject() as RenderBox?;
      final result = await SharePlus.instance.share(
        ShareParams(
          text: '${current.body}\n\n${current.author.name} · Revon Fit AI',
          sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
      if (result.status == ShareResultStatus.success && actions.active(generation) && !actions.hides(current.author.id)) {
        await session.api.post('posts/${post.id}/share');
      }
      return null;
    });
  }

  Future<void> _delete(BuildContext context) async {
    final t = context.t;
    if (!await context.confirm(t.deletePost, text: t.cannotUndo, yes: t.delete) || !context.mounted) return;
    await context.attempt(() async {
      final result = await session.api.delete('posts/${post.id}');
      onChanged(null);
      return result.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget action(IconData icon, String tooltip, String? label, VoidCallback onTap, {bool on = false}) => Tooltip(
      message: tooltip,
      child: TextButton.icon(
        style: TextButton.styleFrom(
          foregroundColor: on ? Palette.gold : Palette.silver,
          padding: const EdgeInsets.symmetric(horizontal: 10),
        ),
        onPressed: onTap,
        icon: Icon(icon, size: 21, semanticLabel: tooltip),
        label: Text(label ?? ''),
      ),
    );
    return CommunityVisibility(
      authorId: post.author.id,
      child: Panel(
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 4),
        onTap: full
            ? null
            : () async {
                await context.go(PostScreen(post: post, onChanged: onChanged));
              },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Avatar(post.author.photoUrl, size: 40),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(post.author.name, style: context.text.titleMedium),
                      Text(context.ago(post.createdAt), style: context.text.bodySmall!.copyWith(color: Palette.silver)),
                    ],
                  ),
                ),
                PersonMenu(author: post.author, kind: ReportKind.post, contentId: post.id, onDelete: () => _delete(context)),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 8, 4),
              child: Text(
                post.body,
                style: context.text.bodyLarge,
                maxLines: full ? null : 8,
                overflow: full ? null : TextOverflow.ellipsis,
              ),
            ),
            Row(
              children: [
                action(
                  post.liked ? Icons.favorite : Icons.favorite_border,
                  post.liked ? t.unlike : t.like,
                  context.number(post.likes),
                  () => _set(context, 'like', !post.liked),
                  on: post.liked,
                ),
                action(
                  Icons.mode_comment_outlined,
                  t.comments,
                  context.number(post.comments),
                  full ? () {} : () => context.go(PostScreen(post: post, onChanged: onChanged)),
                ),
                const Spacer(),
                IconButton(
                  tooltip: t.share,
                  color: Palette.silver,
                  icon: const Icon(Icons.share_outlined, size: 21),
                  onPressed: () => _share(context),
                ),
                IconButton(
                  tooltip: post.bookmarked ? t.removeBookmark : t.bookmark,
                  icon: Icon(
                    post.bookmarked ? Icons.bookmark : Icons.bookmark_border,
                    size: 23,
                    color: post.bookmarked ? Palette.gold : Palette.silver,
                  ),
                  onPressed: () => _set(context, 'bookmark', !post.bookmarked),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PostScreen extends StatefulWidget {
  const PostScreen({super.key, required this.post, required this.onChanged});

  final Post post;
  final void Function(Json?) onChanged;

  @override
  State<PostScreen> createState() => _PostScreenState();
}

class _PostScreenState extends State<PostScreen> {
  late Future<ApiResult> _detail;
  @override
  void initState() {
    super.initState();
    _detail = session.api.get('posts/${widget.post.id}');
    session.revision.addListener(_refresh);
  }

  @override
  void dispose() {
    session.revision.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    setState(() => _detail = session.api.get('posts/${widget.post.id}'));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.t.post),
      actions: [
        IconButton(
          tooltip: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
          icon: const Icon(Icons.refresh),
          onPressed: session.changed,
        ),
      ],
    ),
    body: FutureBuilder<ApiResult>(
      future: _detail,
      builder: (c, snapshot) {
        final Widget body;
        if (snapshot.connectionState != ConnectionState.done) {
          body = const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          body = ErrorView(error: snapshot.error!, retry: _refresh);
        } else {
          body = _PostBody(post: Post(snapshot.requireData.map), onChanged: widget.onChanged);
        }
        return CommunityVisibility(authorId: widget.post.author.id, hidden: Center(child: Text(c.t.noPosts)), child: body);
      },
    ),
  );
}

class _PostBody extends StatefulWidget {
  const _PostBody({required this.post, required this.onChanged});
  final Post post;
  final void Function(Json?) onChanged;
  @override
  State<_PostBody> createState() => _PostBodyState();
}

class _PostBodyState extends State<_PostBody> {
  late Post _post = widget.post;
  final _text = TextEditingController();
  int _reload = 0;

  @override
  void didUpdateWidget(_PostBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.post.id != widget.post.id || oldWidget.post.j != widget.post.j) {
      _post = widget.post;
      _reload++;
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _changed(Json? json) {
    if (!mounted) return;
    widget.onChanged(json);
    json == null ? Navigator.pop(context) : setState(() => _post = Post(json));
  }

  Future<void> _refreshPost() async => _changed((await session.api.get('posts/${_post.id}')).map);

  Future<void> _send() async {
    if (!await CommunityActions.current.allowPublication(context) || !mounted) return;
    final sent = await context.attempt(() async {
      await session.api.post('posts/${_post.id}/comments', {'body': _text.text.trim()});
      return null;
    });
    if (!sent || !mounted) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _text.clear();
      _reload++;
    });
    await context.attempt(() async {
      await _refreshPost();
      return null;
    });
  }

  Future<void> _deleteComment(Comment comment, void Function(Json?) replace) async {
    final t = context.t;
    if (!await context.confirm(t.deleteComment, text: t.cannotUndo, yes: t.delete) || !mounted) return;
    await context.attempt(() async {
      final result = await session.api.delete('comments/${comment.id}');
      replace(null);
      await _refreshPost();
      return result.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
      children: [
        Expanded(
          child: PagedList(
            key: ValueKey(_reload),
            path: 'posts/${_post.id}/comments',
            header: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: PostCard(_post, onChanged: _changed, full: true),
              ),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: SectionTitle(t.comments)),
            ],
            item: (context, json, replace) {
              final c = Comment(json);
              return CommunityVisibility(
                authorId: c.author.id,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Avatar(c.author.photoUrl, size: 36),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(
                            TextSpan(
                              text: c.author.name,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                              children: [
                                TextSpan(
                                  text: '  ${context.ago(c.createdAt)}',
                                  style: const TextStyle(color: Palette.muted, fontWeight: FontWeight.w400, fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                          Text(c.body),
                        ],
                      ),
                    ),
                    PersonMenu(author: c.author, kind: ReportKind.comment, contentId: c.id, onDelete: () => _deleteComment(c, replace)),
                  ],
                ),
              );
            },
            empty: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Text(t.noComments, style: muted(context)),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _text,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 1000,
                    buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(hintText: t.writeComment),
                  ),
                ),
                SendButton(onPressed: _text.text.trim().isEmpty ? null : _send),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class SendButton extends StatefulWidget {
  const SendButton({super.key, required this.onPressed});

  final Future<void> Function()? onPressed;

  @override
  State<SendButton> createState() => _SendButtonState();
}

class _SendButtonState extends State<SendButton> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.t.send,
    iconSize: 26,
    color: Palette.gold,
    disabledColor: Palette.muted,
    icon: _busy ? const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 2.5)) : const Icon(Icons.send),
    onPressed: _busy || widget.onPressed == null
        ? null
        : () async {
            setState(() => _busy = true);
            await widget.onPressed!();
            if (mounted) setState(() => _busy = false);
          },
  );
}
