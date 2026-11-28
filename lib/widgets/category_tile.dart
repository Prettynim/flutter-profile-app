import 'package:flutter/material.dart';

import '../models/favorite_category.dart';

/// Child widget: one category row with a checkbox.
///
/// The parent (FavoritesScreen) passes the category, whether it is
/// selected, and an onToggle callback. When the user taps the row,
/// the child calls onToggle so the parent can update its list.
class CategoryTile extends StatelessWidget {
  final FavoriteCategory category;
  final bool isSelected;
  final VoidCallback onToggle;

  const CategoryTile({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      value: isSelected,
      onChanged: (_) => onToggle(),
      title: Text(category.name),
      secondary: CircleAvatar(
        backgroundColor: category.color.withValues(alpha: 0.15),
        child: Icon(category.icon, color: category.color),
      ),
    );
  }
}
