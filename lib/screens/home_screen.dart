import 'package:flutter/material.dart';

import '../models/favorite_category.dart';
import '../services/favorites_storage.dart';
import '../widgets/profile_form.dart';
import '../widgets/student_profile.dart';
import 'favorites_screen.dart';

/// Main (Profile) screen: intro header, profile card, favorites and the form.
///
/// This is a StatefulWidget because it keeps the list of favorite
/// categories that the user picks on the Favorites screen.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Favorite categories chosen on the Favorites screen
  List<String> _favorites = [];

  // Message about the favorites.txt file (shown on the favorites card)
  String _fileStatus = '';

  @override
  void initState() {
    super.initState();
    _loadSavedFavorites(); // read favorites.txt when the app starts
  }

  /// Week 8: loads the favorites saved in favorites.txt (async/await).
  Future<void> _loadSavedFavorites() async {
    final saved = await FavoritesStorage.loadFavorites();
    if (!mounted) return;

    setState(() {
      if (saved == null) {
        _fileStatus = 'No saved favorites yet';
      } else {
        // keep only names that are still in the category list
        _favorites = saved
            .where((name) => allCategories.any((c) => c.name == name))
            .toList();
        _fileStatus = 'Loaded from ${FavoritesStorage.fileName}';
      }
    });
  }

  /// Opens the Favorites screen and waits for the updated list.
  Future<void> _openFavorites() async {
    final result = await Navigator.push<List<String>>(
      context,
      MaterialPageRoute(
        builder: (context) => FavoritesScreen(initialFavorites: _favorites),
      ),
    );

    // result is null when the user goes back without saving
    if (result != null) {
      setState(() {
        _favorites = result;
        _fileStatus = FavoritesStorage.lastSaveSucceeded
            ? 'Saved to ${FavoritesStorage.fileName}'
            : 'Not saved to file';
      });
    }
  }

  /// Long press on the profile card (gesture event).
  void _onProfileLongPress() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _favorites.isEmpty
                ? 'Hi Young Min! Tap "View My Favorites" to pick your categories.'
                : 'Hi Young Min! You have ${_favorites.length} favorite '
                    '${_favorites.length == 1 ? 'category' : 'categories'}.',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile & Favorites'),
      ),
      drawer: _buildDrawer(colors),
      body: ProfileForm(
        favorites: _favorites,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header with intro text, icon and image
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.waving_hand_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Tell us about yourself!',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Image.asset(
                    'assets/images/profile_banner.png',
                    width: 110,
                    fit: BoxFit.contain,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Profile card (StatelessWidget) with a long-press gesture
            GestureDetector(
              onLongPress: _onProfileLongPress,
              child: const StudentProfile(
                name: 'Young Min Kim',
                program: 'ITAD - Information Technology Application Development',
                degree: 'Bachelor of Applied Science',
                school: 'Edmonds College',
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Tip: long press your profile card',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),

            // Favorites summary and the View My Favorites button
            _buildFavoritesCard(colors),
          ],
        ),
      ),
    );
  }

  // Week 7: drawer menu with branding and navigation options
  Widget _buildDrawer(ColorScheme colors) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.primary, colors.tertiary],
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.person_rounded,
                      color: Colors.white, size: 26),
                ),
                SizedBox(height: 8),
                // maxLines keeps the header from overflowing on small screens
                Text(
                  'My Profile & Favorites',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Young Min Kim · Edmonds College',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.person_outline, color: colors.primary),
            title: const Text('Profile'),
            onTap: () => Navigator.pop(context), // close the drawer
          ),
          ListTile(
            leading: Icon(Icons.favorite_border, color: colors.primary),
            title: const Text('My Favorites'),
            onTap: () {
              Navigator.pop(context); // close the drawer first
              _openFavorites();
            },
          ),
          ListTile(
            leading: Icon(Icons.file_open_outlined, color: colors.primary),
            title: const Text('Load Saved Favorites'),
            subtitle: Text(FavoritesStorage.fileName),
            onTap: () {
              Navigator.pop(context);
              _loadSavedFavorites();
            },
          ),
        ],
      ),
    );
  }

  // Card that shows the saved favorites and opens the Favorites screen
  Widget _buildFavoritesCard(ColorScheme colors) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.favorite_rounded, color: colors.tertiary),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'My Favorites',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  '${_favorites.length} selected',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_favorites.isEmpty)
              Text(
                'No favorite categories yet.',
                style: TextStyle(color: colors.onSurfaceVariant),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _favorites.map((name) {
                  final category = categoryByName(name);
                  return Chip(
                    avatar: Icon(category.icon, size: 18, color: category.color),
                    label: Text(name),
                  );
                }).toList(),
              ),
            if (_fileStatus.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.description_outlined,
                      size: 16, color: colors.primary),
                  const SizedBox(width: 6),
                  Text(
                    _fileStatus,
                    style: TextStyle(fontSize: 12, color: colors.primary),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _openFavorites,
                icon: const Icon(Icons.favorite_border),
                label: const Text(
                  'View My Favorites',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
