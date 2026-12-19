import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:feature_catalog/src/data/catalog_repository.dart';
import 'package:feature_catalog/src/domain/product_search.dart';
import 'package:flutter/material.dart';

/// Browse and search products.
/// [onCheckout] is decided by the SHELL – catalog doesn't know checkout exists.
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key, required this.repository, this.onCheckout});

  final CatalogRepository repository;
  final VoidCallback? onCheckout;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Catalog')),
    floatingActionButton: onCheckout == null
        ? null
        : FloatingActionButton.extended(
            onPressed: onCheckout,
            icon: const Icon(Icons.shopping_cart_checkout),
            label: const Text('Checkout'),
          ),
    body: AppAsyncView<List<Product>>(
      load: repository.fetchProducts,
      builder: (context, products, _) => _SearchableList(products: products),
    ),
  );
}

class _SearchableList extends StatefulWidget {
  const _SearchableList({required this.products});

  final List<Product> products;

  @override
  State<_SearchableList> createState() => _SearchableListState();
}

class _SearchableListState extends State<_SearchableList> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final visible = searchProducts(widget.products, _query);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Search food',
            border: OutlineInputBorder(),
          ),
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: AppSpacing.md),
        if (visible.isEmpty) const Center(child: Text('Nothing matches.')),
        for (final p in visible)
          Card(
            child: ListTile(
              leading: Icon(Icons.fastfood, color: context.appColors.primary),
              title: Text(p.name),
              trailing: Text(formatCents(p.priceCents)),
            ),
          ),
      ],
    );
  }
}
