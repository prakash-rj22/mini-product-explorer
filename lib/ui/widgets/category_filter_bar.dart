import 'package:material_ui/material_ui.dart';

/// Displays a horizontal scrollable row of category filter chips.
class CategoryFilterBar extends StatelessWidget {
  /// Raw category names returned by the API (excluding `'All'`).
  final List<String> categories;

  /// Currently active category value (`'All'` or one of [categories]).
  final String selectedCategory;

  /// Called with the selected raw category value when a chip is tapped.
  final ValueChanged<String> onCategorySelected;

  const CategoryFilterBar({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final allCategories = ['All', ...categories];

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: allCategories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = allCategories[index];
          final isSelected = category == selectedCategory;

          return ChoiceChip(
            label: Text(formatCategoryLabel(category)),
            selected: isSelected,
            onSelected: (_) => onCategorySelected(category),
          );
        },
      ),
    );
  }

  /// Formats an API category string (such as `"men's clothing"`) into Title Case.
  static String formatCategoryLabel(String category) {
    if (category == 'All') return 'All';

    return category
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }
}
