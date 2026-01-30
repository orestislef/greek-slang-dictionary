import '../models/lemma.dart';
import 'database_service.dart';

class LemmaService {
  static Future<void> initialize() async {
    await DatabaseService.populateDatabaseIfNeeded();
  }

  static Future<List<Lemma>> getLemmasPaginated({
    required int offset,
    required int limit,
    String? searchQuery,
  }) async {
    return await DatabaseService.getLemmasPaginated(
      offset: offset,
      limit: limit,
      searchQuery: searchQuery,
    );
  }

  static Future<int> getLemmasCount({String? searchQuery}) async {
    return await DatabaseService.getLemmasCount(searchQuery: searchQuery);
  }

  static Future<List<String>> getSearchSuggestions(String query) async {
    return await DatabaseService.getSearchSuggestions(query);
  }

  static Future<Lemma?> getLemmaByTitle(String title) async {
    return await DatabaseService.getLemmaByTitle(title);
  }
}
