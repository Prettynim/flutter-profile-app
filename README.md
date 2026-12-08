# Flutter Profile App – My Profile & Favorites

A Flutter app where a student fills in a profile, picks favorite categories on a
separate screen, and sees the saved favorites on the Profile and Summary screens.
It was built for the ITAD 400 Mobile App Development course at Edmonds College
(midterm project, extended in the final project).

Built with **Flutter 3.47 / Dart 3.13**, Material 3, and one extra package:
[`path_provider`](https://pub.dev/packages/path_provider).

📄 **Full project report (PDF):** [docs/Final_Project_Report.pdf](docs/Final_Project_Report.pdf)

---

## Screenshots

| Profile screen | Long press (gesture) | Drawer menu | Favorites screen |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/01_profile.png" width="200"> | <img src="docs/screenshots/02_long_press.png" width="200"> | <img src="docs/screenshots/03_drawer.png" width="200"> | <img src="docs/screenshots/04_favorites.png" width="200"> |

| Save confirmation | Back on Profile | Clear confirmation | Loaded after restart |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/05_saved_dialog.png" width="200"> | <img src="docs/screenshots/06_back_to_profile.png" width="200"> | <img src="docs/screenshots/07_clear_dialog.png" width="200"> | <img src="docs/screenshots/08_loaded_from_file.png" width="200"> |

---

## Features

| Feature | What it does | Flutter concept |
|---|---|---|
| Profile form | Name (validated), checkbox, Android / iOS radio buttons, 1–10 slider, category dropdown | `Form`, `TextFormField`, `Checkbox`, `Radio`, `Slider`, `DropdownButton` |
| View My Favorites | Button that opens the Favorites screen | `ElevatedButton`, `Navigator.push` |
| Long press | Long press on the profile card shows a greeting | `GestureDetector.onLongPress`, `SnackBar` |
| Drawer | Menu with Profile, My Favorites and Load Saved Favorites | `Drawer`, `ListTile` |
| Favorites screen | Tap a category to add or remove it; tap the **X** on a chip to remove it | `List<String>`, `setState()` |
| Child widget with a callback | Each category row reports taps back to its parent | `CategoryTile` + `VoidCallback` |
| Confirmation dialogs | "Favorites Saved" after saving, "Clear the form?" before resetting | `AlertDialog`, `showDialog` |
| Saved to a file | Favorites are written to `favorites.txt` and loaded when the app starts | `path_provider`, `File`, `async` / `await` |
| Summary screen | Shows everything the user entered, including favorites | Passing data through constructors |
| One theme | Indigo / purple colors, rounded cards and the same header on every screen | `ThemeData`, `ColorScheme.fromSeed` |

---

## How it works

### Screen flow

```mermaid
flowchart LR
    P[Profile screen<br/>HomeScreen] -- "View My Favorites<br/>Navigator.push(favorites)" --> F[Favorites screen<br/>FavoritesScreen]
    F -- "Save Favorites<br/>AlertDialog, then Navigator.pop(list)" --> P
    F -- "Back to Profile<br/>Navigator.pop()" --> P
    P -- "Submit<br/>Navigator.push(values)" --> S[Summary screen]
    S -- "Start Over" --> P
    F -. "saveFavorites()" .-> T[(favorites.txt)]
    T -. "loadFavorites() on start" .-> P
```

### 1. The favorites list and `setState()`

The Favorites screen keeps the selected categories in a `List<String>`.
Tapping a category adds it or removes it inside `setState()`, so Flutter rebuilds
the screen and the checkboxes, count and chips update right away.

```dart
// lib/screens/favorites_screen.dart
late final List<String> _selected = List<String>.from(widget.initialFavorites);

void _toggleCategory(String name) {
  setState(() {
    if (_selected.contains(name)) {
      _selected.remove(name);
    } else {
      _selected.add(name);
    }
  });
}
```

### 2. Parent → child with a callback

Each row is a `CategoryTile` (a `StatelessWidget`). The parent passes the data and
an `onToggle` callback; the child calls it when tapped, and the parent updates its list.

```dart
CategoryTile(
  category: category,
  isSelected: _selected.contains(category.name),
  onToggle: () {
    _toggleCategory(category.name);
  },
)
```

### 3. Navigation that passes data both ways

The Profile screen sends the current favorites to the Favorites screen and
`await`s the result. **Save Favorites** returns the new list with `Navigator.pop`,
and the Profile screen stores it with `setState()`.

```dart
// lib/screens/home_screen.dart
final result = await Navigator.push<List<String>>(
  context,
  MaterialPageRoute(
    builder: (context) => FavoritesScreen(initialFavorites: _favorites),
  ),
);
if (result != null) {
  setState(() {
    _favorites = result;
  });
}
```

### 4. Saving to a file with `async` / `await`

`FavoritesStorage` writes the list to `favorites.txt` in the app documents folder
and reads it back when the app starts, so favorites survive a restart.

```dart
// lib/services/favorites_storage.dart
final directory = await getApplicationDocumentsDirectory();
final file = File('${directory.path}/favorites.txt');
await file.writeAsString(favorites.join('\n'));
```

---

## Project structure

```
lib/
├── main.dart                      # App entry point and theme
├── models/
│   └── favorite_category.dart     # FavoriteCategory class and the category list
├── screens/
│   ├── home_screen.dart           # Profile screen: favorites, long press, Drawer
│   ├── favorites_screen.dart      # Select / remove / save favorites
│   └── summary_screen.dart        # Shows the submitted values
├── services/
│   └── favorites_storage.dart     # Saves and loads favorites.txt
└── widgets/
    ├── category_tile.dart         # Child widget with an onToggle callback
    ├── profile_form.dart          # Form with all the input widgets
    └── student_profile.dart       # Profile card
assets/images/profile_banner.png   # Header image
docs/                              # Screenshots and the project report
```

---

## Run the app

Requirements: Flutter SDK 3.x and Android Studio with an Android emulator (tested on a Medium Phone, API 37).

```bash
git clone https://github.com/Prettynim/flutter-profile-app.git
cd flutter-profile-app
flutter pub get
flutter run
```

Or open the folder in Android Studio, pick an emulator, and press **Run**.

---

## Author

**Young Min Kim** · ITAD 400 Mobile App Development · Edmonds College · 2026
