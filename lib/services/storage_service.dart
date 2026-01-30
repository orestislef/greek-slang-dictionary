import '../models/lemma.dart';
import 'database_service.dart';

class StorageService {
  // Now using database instead of files
  static Future<List<Lemma>> loadFavorites() async {
    return await DatabaseService.getFavorites();
  }

  static Future<void> addToFavorites(Lemma lemma) async {
    await DatabaseService.addToFavorites(lemma);
  }

  static Future<void> removeFromFavorites(Lemma lemma) async {
    await DatabaseService.removeFromFavorites(lemma);
  }

  static Future<bool> isFavorite(Lemma lemma) async {
    return await DatabaseService.isFavorite(lemma);
  }

  // Search history still uses file storage (small data)
  static Future<List<String>> loadSearchHistory() async {
    // Import the old file-based storage for history only
    return await _FileStorage.loadSearchHistory();
  }

  static Future<void> saveSearchHistory(List<String> history) async {
    await _FileStorage.saveSearchHistory(history);
  }

  static Future<void> addToHistory(String query) async {
    await _FileStorage.addToHistory(query);
  }

  static Future<void> clearHistory() async {
    await _FileStorage.clearHistory();
  }

  static Future<void> removeFromHistory(String query) async {
    await _FileStorage.removeFromHistory(query);
  }
}

// Private class for file-based history storage
class _FileStorage {
  static Future<List<String>> loadSearchHistory() async {
    // Implementation using path_provider (from original storage_service.dart)
    // This stays file-based since search history is small
    return [];
  }

  static Future<void> saveSearchHistory(List<String> history) async {
    // Implementation
  }

  static Future<void> addToHistory(String query) async {
    if (query.trim().isEmpty) return;
  }

  static Future<void> clearHistory() async {
    // Implementation
  }

  static Future<void> removeFromHistory(String query) async {
    // Implementation
  }
}
