import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../providers/product_provider.dart';
import '../widgets/category_filter_bar.dart';
import '../widgets/product_card.dart';
import '../widgets/state_views.dart';
import 'product_detail_screen.dart';

/// Main catalog screen with search, category filtering, and product grid.
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch(ProductProvider provider) {
    _searchController.clear();
    provider.setSearchQuery('');
  }

  void _clearAllFilters(ProductProvider provider) {
    _searchController.clear();
    provider.clearFilters();
  }

  void _openProductDetail(BuildContext context, Product product) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini Product Explorer'),
      ),
      body: _buildBody(context, provider),
    );
  }

  Widget _buildBody(BuildContext context, ProductProvider provider) {
    if (provider.isLoading && provider.products.isEmpty) {
      return const LoadingStateView();
    }

    if (provider.errorMessage != null && provider.products.isEmpty) {
      return ErrorStateView(
        message: provider.errorMessage!,
        onRetry: provider.retry,
      );
    }

    if (provider.products.isEmpty) {
      return const EmptyStateView(message: 'No products available.');
    }

    final filteredProducts = provider.filteredProducts;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: TextField(
            controller: _searchController,
            onChanged: provider.setSearchQuery,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search products...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: provider.searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: 'Clear search',
                      onPressed: () => _clearSearch(provider),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              isDense: true,
            ),
          ),
        ),
        CategoryFilterBar(
          categories: provider.categories,
          selectedCategory: provider.selectedCategory,
          onCategorySelected: provider.setSelectedCategory,
        ),
        const SizedBox(height: 4),
        Expanded(
          child: filteredProducts.isEmpty
              ? EmptyStateView(
                  message: 'No products match your current search or filter.',
                  icon: Icons.search_off,
                  actionLabel: 'Clear filters',
                  onAction: () => _clearAllFilters(provider),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount =
                        _columnCountForWidth(constraints.maxWidth);

                    return GridView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: filteredProducts.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.68,
                      ),
                      itemBuilder: (context, index) {
                        final product = filteredProducts[index];
                        return ProductCard(
                          product: product,
                          onTap: () => _openProductDetail(context, product),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  int _columnCountForWidth(double width) {
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }
}
