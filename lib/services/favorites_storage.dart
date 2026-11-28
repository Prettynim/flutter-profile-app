import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Saves and loads the favorite categories in a text file
/// (favorites.txt), one category per line.
class FavoritesStorage {
  static const String fileName = 'favorites.txt';

  /// True when the last saveFavorites() call wrote the file.
  static bool lastSaveSucceeded = false;

  /// Returns the favorites.txt file in the app documents folder.
  static Future<File> _getFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$fileName');
  }

  /// Writes the list to the file. Returns true when it was saved.
  static Future<bool> saveFavorites(List<String> favorites) async {
    try {
      final file = await _getFile();
      await file.writeAsString(favorites.join('\n'));
      lastSaveSucceeded = true;
    } catch (e) {
      lastSaveSucceeded = false; // the file could not be written
    }
    return lastSaveSucceeded;
  }

  /// Reads the list from the file. Returns null when no file was saved yet.
  static Future<List<String>?> loadFavorites() async {
    try {
      final file = await _getFile();
      if (!await file.exists()) {
        return null;
      }
      final text = await file.readAsString();
      return parse(text);
    } catch (e) {
      return null;
    }
  }

  /// Turns the file text into a list (skips empty lines and extra spaces).
  static List<String> parse(String text) {
    return text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }
}
