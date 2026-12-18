import 'package:material_ui/material_ui.dart';

import '../../providers/product_provider.dart';

/// Surfaces any pending [ProductProvider.favoriteErrorMessage] once via SnackBar.
void showPendingFavoriteError(BuildContext context, ProductProvider provider) {
  final message = provider.favoriteErrorMessage;
  if (message == null) return;

  provider.clearFavoriteError();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  });
}

/// Displays a centered progress indicator while data is loading.
class LoadingStateView extends StatelessWidget {
  /// Optional status text shown beneath the spinner.
  final String message;

  const LoadingStateView({
    super.key,
    this.message = 'Loading products...',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// Displays a centered message when there are no items to show.
class EmptyStateView extends StatelessWidget {
  /// Explanation shown to the user.
  final String message;

  /// Optional icon displayed above [message].
  final IconData icon;

  /// Optional action button label (for example, clearing filters).
  final String? actionLabel;

  /// Optional callback invoked when the action button is tapped.
  final VoidCallback? onAction;

  const EmptyStateView({
    super.key,
    this.message = 'No products found.',
    this.icon = Icons.inventory_2_outlined,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 56,
              color: colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Displays an error message with an explicit Retry button.
class ErrorStateView extends StatelessWidget {
  /// User-readable error description.
  final String message;

  /// Callback invoked when the user taps Retry.
  final VoidCallback onRetry;

  const ErrorStateView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              size: 56,
              color: colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
