import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _unread = false;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.notifications),
        actions: [
          if (_unread)
            IconButton(
              tooltip: t.markAllRead,
              icon: const Icon(Icons.done_all),
              onPressed: () async {
                final done = await context.attempt(() async => (await session.api.put('notifications/read-all')).message);
                if (done) session.changed();
              },
            ),
        ],
      ),
      body: PagedList(
        path: 'notifications',
        onLoaded: (r) => setState(() => _unread = (r.meta['unread'] as int? ?? 0) > 0),
        empty: EmptyView(icon: Icons.notifications_none, title: t.noNotifications),
        item: (context, json, replace) {
          final n = Notice(json);
          return Panel(
            onTap: n.read
                ? null
                : () async {
                    final done = await context.attempt(() async => (await session.api.put('notifications/${n.id}/read')).message);
                    if (done && context.mounted) replace({...json, 'is_read': true});
                  },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 7, right: 12),
                  child: Icon(Icons.circle, size: 10, color: n.read ? Palette.line : Palette.gold, semanticLabel: n.read ? null : t.unread),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(n.title, style: context.text.titleMedium),
                      Text(n.message),
                      gap4,
                      Text(context.ago(n.createdAt), style: context.text.bodySmall!.copyWith(color: Palette.muted)),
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
