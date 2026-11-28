# My Profile & Favorites - Final Project

Final project (Part 2) for the Flutter mobile development course. It extends the
midterm My Profile & Favorites app with navigation, favorites management,
dialogs and gestures.

## New in the final project
- **View My Favorites** button on the Profile screen opens the Favorites screen.
- **Long press** on the profile card shows a message (gesture handling).
- **FavoritesScreen** lists categories (Games, Education, Shopping, Music,
  Social Media, Sports, Travel). Tap to add or remove; tap the X on a chip to remove.
- Favorites are kept in a `List<String>` and updated with `setState()`.
- **Save Favorites** shows an AlertDialog and returns the list to the Profile
  screen with `Navigator.pop`. **Back to Profile** returns without saving.
- **Clear** asks for confirmation with an AlertDialog.
- The Summary screen also shows the saved favorites (data passed between widgets).

## Update (Weeks 7–8 concepts)
- **Drawer navigation** (Week 7): menu with a branded header and Profile,
  My Favorites and Load Saved Favorites options.
- **Parent and child widgets with a callback** (Week 8): `CategoryTile` is a
  StatelessWidget child. FavoritesScreen passes it the category, whether it is
  selected, and an `onToggle` callback that updates the parent's list.
- **File handling** (Week 8): Save Favorites writes the list to `favorites.txt`
  with `path_provider` and `async`/`await`. The Profile screen reads the file
  when the app starts, so favorites are kept after the app is closed.

## Files
- `lib/main.dart` - app entry and theme
- `lib/models/favorite_category.dart` - FavoriteCategory class and category list
- `lib/screens/home_screen.dart` - Profile screen (StatefulWidget, keeps the favorites list)
- `lib/screens/favorites_screen.dart` - FavoritesScreen (select / remove / save)
- `lib/screens/summary_screen.dart` - SummaryScreen (shows the submitted values)
- `lib/widgets/student_profile.dart` - StudentProfile (StatelessWidget)
- `lib/widgets/profile_form.dart` - ProfileForm (StatefulWidget with Form and inputs)
- `lib/widgets/category_tile.dart` - CategoryTile (child widget with an onToggle callback)
- `lib/services/favorites_storage.dart` - saves and loads favorites.txt

## Run
```
flutter pub get
flutter run
```
