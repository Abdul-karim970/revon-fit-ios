import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../core/models.dart';
import '../core/session.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

class ShopTab extends StatefulWidget {
  const ShopTab({super.key});

  @override
  State<ShopTab> createState() => _ShopTabState();
}

class _ShopTabState extends State<ShopTab> {
  String _term = '';
  int? _category;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.tabShop)),
      body: LoadView(
        refresh: false,
        load: () async => (await session.api.get('product-categories')).list,
        builder: (context, categories, _) => PagedList(
          grid: true,
          path: 'products',
          query: {'q': _term, 'category_id': _category},
          header: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: SearchField(hint: t.searchProducts, onChanged: (v) => setState(() => _term = v)),
            ),
            FilterChips(
              options: {for (final c in categories) Category(c).id: Category(c).name},
              selected: _category,
              onChanged: (v) => setState(() => _category = v),
            ),
            gap4,
          ],
          item: (_, json, _) => _ProductCard(Product(json)),
          empty: EmptyView(icon: Icons.shopping_bag_outlined, title: t.noProducts),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.all(10),
    onTap: () => context.go(ProductScreen(product: product)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NetImage(product.imageUrl, icon: Icons.shopping_bag_outlined, width: double.infinity, height: 120),
        gap8,
        Expanded(
          child: Text(
            product.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodyMedium!.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          product.available ? context.money(product.price, product.currency) : context.t.outOfStock,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: product.available ? Palette.gold : Palette.muted),
        ),
      ],
    ),
  );
}

class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(product.category.name)),
    body: ListView(
      padding: pagePadding,
      children: [
        NetImage(product.imageUrl, icon: Icons.shopping_bag_outlined, height: 300, radius: 14),
        gap16,
        Text(product.name, style: context.text.headlineSmall),
        gap8,
        Text(context.money(product.price, product.currency), style: context.text.headlineSmall!.copyWith(color: Palette.gold)),
        gap4,
        Text(
          product.available ? context.t.inStock : context.t.outOfStock,
          style: TextStyle(color: product.available ? Palette.green : Palette.red, fontWeight: FontWeight.w600),
        ),
        gap16,
        Text(product.description, style: context.text.bodyLarge),
      ],
    ),
  );
}
