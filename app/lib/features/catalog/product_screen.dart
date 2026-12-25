import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:core/core.dart';

import '../../widgets/load_error.dart';
import '../../widgets/loading.dart';
import 'stock_text.dart';

/// One product with its price, description, category and availability
/// (PRD stories 12 to 14).
class ProductScreen extends ConsumerWidget {
  const ProductScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ProductNotifierProvider provider = productNotifierProvider(id);
    Future<void> refresh() => ref.read(provider.notifier).refresh();
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.shop.productTitle)),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.md),
          children: <Widget>[
            ref
                .watch(provider)
                .when(
                  loading: () => const Loading(),
                  data: _Details.new,
                  error: (Failure failure) =>
                      LoadError(message: failure.userMessage, onRetry: refresh),
                ),
          ],
        ),
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details(this.details);

  final ProductDetails details;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final Product product = details.product;
    final String? category = product.category;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (details.outdated) const _OutdatedNote(),
        Text(product.name, style: text.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        Text(
          AppStrings.shop.price(product.price, product.currency),
          style: text.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        StockText(product),
        if (category != null && category.trim().isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Text(AppStrings.shop.category, style: text.bodySmall),
          Text(category),
        ],
        if (product.description.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Text(product.description),
        ],
      ],
    );
  }
}

class _OutdatedNote extends StatelessWidget {
  const _OutdatedNote();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Row(
      children: <Widget>[
        const Icon(Icons.cloud_off_outlined),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(AppStrings.common.staleData)),
      ],
    ),
  );
}
