import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../providers/product_provider.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/state_views.dart';

/// Displays full details for a selected [Product].
class ProductDetailScreen extends StatelessWidget {
  /// Product whose details are shown on this screen.
  final Product product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final provider = context.read<ProductProvider>();
    final isFavorite = context.select<ProductProvider, bool>(
      (p) => p.isFavorite(product.id),
    );
    context.select<ProductProvider, String?>((p) => p.favoriteErrorMessage);
    showPendingFavoriteError(context, provider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Details'),
        actions: [
          IconButton(
            tooltip:
                isFavorite ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? colorScheme.error : null,
            ),
            onPressed: () =>
                context.read<ProductProvider>().toggleFavorite(product.id),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 280,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: CachedNetworkImage(
                    imageUrl: product.image,
                    fit: BoxFit.contain,
                    placeholder: (context, url) => const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    errorWidget: (context, url, error) => Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        size: 56,
                        color: colorScheme.outline,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Chip(
                  label: Text(
                    CategoryFilterBar.formatCategoryLabel(product.category),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  product.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '\$${product.price.toStringAsFixed(2)}',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildRatingRow(context),
                const SizedBox(height: 20),
                Text(
                  'Description',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.description,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRatingRow(BuildContext context) {
    final theme = Theme.of(context);
    final rate = product.rating.rate;

    return Row(
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            _starIconForPosition(rate, i),
            size: 20,
            color: Colors.amber.shade700,
          ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            '${rate.toStringAsFixed(1)} (${product.rating.count} reviews)',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  IconData _starIconForPosition(double rate, int position) {
    if (rate >= position) return Icons.star;
    if (rate >= position - 0.5) return Icons.star_half;
    return Icons.star_border;
  }
}
