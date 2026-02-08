import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/constants.dart';

/// SortSheet - Bottom sheet with sort options.
/// Matches Section 2.1: Popularity, Price low-high, Price high-low.
class SortSheet extends StatelessWidget {
  final String currentSort;
  final String currentOrder;
  final Function(String sort, String order) onSelect;

  const SortSheet({
    super.key,
    required this.currentSort,
    required this.currentOrder,
    required this.onSelect,
  });

  String get _currentLabel {
    for (final entry in AppConstants.sortApiMap.entries) {
      if (entry.value['sort'] == currentSort &&
          entry.value['order'] == currentOrder) {
        return entry.key;
      }
    }
    return 'Popularity';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text('Sort by', style: AppTheme.displayMedium),
          ),
          const SizedBox(height: 16),

          // Sort options
          ...AppConstants.sortOptions.map((option) {
            final isSelected = option == _currentLabel;
            final apiValues = AppConstants.sortApiMap[option]!;

            return ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
              leading: Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: isSelected ? AppTheme.primary : AppTheme.textTertiary,
                size: 22,
              ),
              title: Text(
                option,
                style: isSelected
                    ? AppTheme.headlineMedium
                    : AppTheme.bodyLarge,
              ),
              onTap: () {
                onSelect(apiValues['sort']!, apiValues['order']!);
                Navigator.pop(context);
              },
            );
          }),

          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
