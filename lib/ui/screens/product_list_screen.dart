import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/product_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/state_views.dart';

/// Main catalog screen showing loading, empty, error, or product grid states.
class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini Product Explorer'),
      ),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(ProductProvider provider) {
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

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = _columnCountForWidth(constraints.maxWidth);

        return GridView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: provider.products.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.68,
          ),
          itemBuilder: (context, index) {
            return ProductCard(product: provider.products[index]);
          },
        );
      },
    );
  }

  int _columnCountForWidth(double width) {
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }
}
