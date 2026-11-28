import 'package:flutter/material.dart';

/// One favorite category the user can pick (a simple class with data).
class FavoriteCategory {
  final String name;
  final IconData icon;
  final Color color;

  const FavoriteCategory({
    required this.name,
    required this.icon,
    required this.color,
  });
}

/// Every category shown on the Favorites screen.
const List<FavoriteCategory> allCategories = [
  FavoriteCategory(
      name: 'Games', icon: Icons.sports_esports, color: Color(0xFF7E57C2)),
  FavoriteCategory(
      name: 'Education', icon: Icons.school, color: Color(0xFF3949AB)),
  FavoriteCategory(
      name: 'Shopping', icon: Icons.shopping_bag, color: Color(0xFFEF6C00)),
  FavoriteCategory(
      name: 'Music', icon: Icons.music_note, color: Color(0xFFD81B60)),
  FavoriteCategory(
      name: 'Social Media', icon: Icons.people, color: Color(0xFF1E88E5)),
  FavoriteCategory(
      name: 'Sports', icon: Icons.sports_soccer, color: Color(0xFF43A047)),
  FavoriteCategory(
      name: 'Travel', icon: Icons.flight_takeoff, color: Color(0xFF00897B)),
];

/// Finds a category by its name.
FavoriteCategory categoryByName(String name) {
  return allCategories.firstWhere((category) => category.name == name);
}
