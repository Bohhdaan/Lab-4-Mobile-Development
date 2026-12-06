import 'package:flutter/material.dart';

import '../data/sample_data.dart';

/// Horizontal row of category chips. `selected == null` means "All".
class CategorySelector extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onSelected;
  final bool showAll;

  const CategorySelector({
    super.key,
    required this.selected,
    required this.onSelected,
    this.showAll = true,
  });

  @override
  Widget build(BuildContext context) {
    final options = [if (showAll) null, ...categories];

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: options.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = options[index];
          return ChoiceChip(
            label: Text(category ?? 'All'),
            avatar: category == null ? null : Icon(categoryIcons[category], size: 18),
            selected: selected == category,
            showCheckmark: false,
            onSelected: (_) => onSelected(category),
          );
        },
      ),
    );
  }
}

/// Bigger round category buttons used on the Home screen.
class CategoryButtons extends StatelessWidget {
  final ValueChanged<String> onTap;

  const CategoryButtons({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;

    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final category = categories[index];
          return InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onTap(category),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: color.withValues(alpha: 0.12),
                  child: Icon(categoryIcons[category], color: color),
                ),
                const SizedBox(height: 6),
                Text(category, style: const TextStyle(fontSize: 12)),
              ],
            ),
          );
        },
      ),
    );
  }
}
