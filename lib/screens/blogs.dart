import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class BlogsScreen extends StatefulWidget {
  const BlogsScreen({super.key});

  @override
  State<BlogsScreen> createState() => _BlogsScreenState();
}

class _BlogsScreenState extends State<BlogsScreen> {
  int? _category;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.blogs)),
      body: LoadView(
        refresh: false,
        load: () async => (await session.api.get('blog-categories')).list,
        builder: (context, categories, _) => PagedList(
          path: 'blogs',
          query: {'category_id': _category},
          header: [
            FilterChips(
              options: {for (final c in categories) Category(c).id: Category(c).name},
              selected: _category,
              onChanged: (v) => setState(() => _category = v),
            ),
          ],
          empty: EmptyView(icon: Icons.article_outlined, title: t.noBlogs),
          item: (context, json, _) {
            final blog = Blog(json);
            return Panel(
              onTap: () => context.go(BlogScreen(blog: blog)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (blog.imageUrl != null) ...[NetImage(blog.imageUrl, width: double.infinity, height: 160), gap12],
                  Text(blog.title, style: context.text.titleLarge),
                  gap4,
                  Text(blog.excerpt, maxLines: 3, overflow: TextOverflow.ellipsis, style: muted(context)),
                  gap8,
                  Text(
                    '${blog.category.name} · ${context.day(blog.publishedAt)}',
                    style: context.text.bodySmall!.copyWith(color: Palette.muted),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class BlogScreen extends StatelessWidget {
  const BlogScreen({super.key, required this.blog});

  final Blog blog;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(blog.category.name)),
    body: LoadView(
      load: () async => Blog((await session.api.get('blogs/${blog.id}')).map),
      builder: (context, full, _) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          if (full.imageUrl != null) ...[NetImage(full.imageUrl, height: 210, radius: 14), gap16],
          Text(full.title, style: context.text.headlineMedium),
          gap8,
          Text(context.day(full.publishedAt), style: muted(context)),
          gap16,
          SelectableText(full.content ?? '', style: context.text.bodyLarge!.copyWith(height: 1.6)),
        ],
      ),
    ),
  );
}
