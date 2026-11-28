import 'package:flutter/material.dart';

import '../models/favorite_category.dart';
import '../services/favorites_storage.dart';
import '../widgets/category_tile.dart';

/// Screen where the user selects and removes favorite categories.
///
/// It receives the current favorites from the Profile screen and returns
/// the updated list with Navigator.pop when the user taps Save.
class FavoritesScreen extends StatefulWidget {
  final List<String> initialFavorites;

  const FavoritesScreen({super.key, required this.initialFavorites});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  // Working copy of the favorites list (changes as the user taps)
  late final List<String> _selected = List<String>.from(widget.initialFavorites);

  /// Adds the category if it is not selected, otherwise removes it.
  void _toggleCategory(String name) {
    setState(() {
      if (_selected.contains(name)) {
        _selected.remove(name);
      } else {
        _selected.add(name);
      }
    });
  }

  /// Removes one category (used by the X on each chip).
  void _removeCategory(String name) {
    setState(() {
      _selected.remove(name);
    });
  }

  /// Saves the list to favorites.txt, shows a confirmation dialog,
  /// then returns the list to the Profile screen.
  Future<void> _saveFavorites() async {
    final colors = Theme.of(context).colorScheme;

    // Week 8: write the list to a file (async/await)
    final savedToFile = await FavoritesStorage.saveFavorites(_selected);
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          icon: Icon(Icons.check_circle, color: colors.primary, size: 48),
          title: const Text('Favorites Saved'),
          content: Text(
            _selected.isEmpty
                ? 'You have not selected any favorite categories.'
                : 'You saved ${_selected.length} favorite '
                    '${_selected.length == 1 ? 'category' : 'categories'}:\n'
                    '${_selected.join(', ')}'
                    '${savedToFile ? '\n\nSaved to ${FavoritesStorage.fileName}' : ''}',
            textAlign: TextAlign.center,
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;
    Navigator.pop(context, _selected); // back to the Profile screen
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header, same style as the Profile and Summary screens
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.primary, colors.tertiary],
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.favorite_rounded,
                      color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pick your favorites',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Tap a category to add or remove it',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Selected favorites
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Favorites (${_selected.length})',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (_selected.isEmpty)
                    Text(
                      'No favorites yet. Choose categories below.',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _selected.map((name) {
                        final category = categoryByName(name);
                        return InputChip(
                          avatar: Icon(category.icon,
                              size: 18, color: category.color),
                          label: Text(name),
                          onDeleted: () => _removeCategory(name),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // All categories with checkboxes
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
                    child: Text(
                      'All Categories',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  // Child widget: data and a callback are passed down
                  ...allCategories.map((category) {
                    return CategoryTile(
                      category: category,
                      isSelected: _selected.contains(category.name),
                      onToggle: () {
                        _toggleCategory(category.name);
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),

      // Back and Save buttons, always visible at the bottom
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Back to Profile'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: _saveFavorites,
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Save Favorites'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
