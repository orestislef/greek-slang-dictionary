import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/lemma.dart';

class DatabaseService {
  static Database? _database;
  static const String _tableName = 'lemmas';
  static const int _databaseVersion = 1;

  static Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'slang_dictionary.db');

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        definition TEXT NOT NULL,
        url TEXT NOT NULL,
        title_normalized TEXT NOT NULL,
        is_favorite INTEGER DEFAULT 0,
        added_to_favorites INTEGER
      )
    ''');

    // Create indexes for fast search
    await db.execute('''
      CREATE INDEX idx_title ON $_tableName(title)
    ''');
    
    await db.execute('''
      CREATE INDEX idx_title_normalized ON $_tableName(title_normalized)
    ''');
    
    await db.execute('''
      CREATE INDEX idx_definition ON $_tableName(definition)
    ''');
    
    await db.execute('''
      CREATE INDEX idx_favorites ON $_tableName(is_favorite, added_to_favorites)
    ''');
  }

  static String _normalizeText(String text) {
    return text.toLowerCase()
        .replaceAll('ά', 'α')
        .replaceAll('έ', 'ε')
        .replaceAll('ή', 'η')
        .replaceAll('ί', 'ι')
        .replaceAll('ό', 'ο')
        .replaceAll('ύ', 'υ')
        .replaceAll('ώ', 'ω')
        .replaceAll('ϊ', 'ι')
        .replaceAll('ϋ', 'υ')
        .replaceAll('ΐ', 'ι')
        .replaceAll('ΰ', 'υ');
  }

  static Future<void> populateDatabaseIfNeeded() async {
    final db = await database;
    final count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM $_tableName'));
    
    if (count == 0) {
      await _populateFromJson();
    }
  }

  static Future<void> _populateFromJson() async {
    final String response = await rootBundle.loadString('assets/lemmas.json');
    final List<dynamic> data = jsonDecode(response);
    
    final db = await database;
    final batch = db.batch();
    
    for (final item in data) {
      batch.insert(_tableName, {
        'title': item['title'],
        'definition': item['definition'],
        'url': item['url'],
        'title_normalized': _normalizeText(item['title']),
        'is_favorite': 0,
      });
    }
    
    await batch.commit(noResult: true);
  }

  // MEMORY-EFFICIENT: Load only requested items with pagination
  static Future<List<Lemma>> getLemmasPaginated({
    required int offset,
    required int limit,
    String? searchQuery,
  }) async {
    final db = await database;
    
    List<Map<String, dynamic>> results;
    
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final normalizedQuery = _normalizeText(searchQuery);
      results = await db.query(
        _tableName,
        where: 'title_normalized LIKE ? OR definition LIKE ?',
        whereArgs: ['%$normalizedQuery%', '%$searchQuery%'],
        orderBy: 'title_normalized ASC',
        limit: limit,
        offset: offset,
      );
    } else {
      results = await db.query(
        _tableName,
        orderBy: 'title_normalized ASC',
        limit: limit,
        offset: offset,
      );
    }
    
    return results.map((map) => _mapToLemma(map)).toList();
  }

  static Future<int> getLemmasCount({String? searchQuery}) async {
    final db = await database;
    
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final normalizedQuery = _normalizeText(searchQuery);
      final result = await db.rawQuery('''
        SELECT COUNT(*) FROM $_tableName 
        WHERE title_normalized LIKE ? OR definition LIKE ?
      ''', ['%$normalizedQuery%', '%$searchQuery%']);
      return Sqflite.firstIntValue(result) ?? 0;
    }
    
    final result = await db.rawQuery('SELECT COUNT(*) FROM $_tableName');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // Get suggestions from database (limited for performance)
  static Future<List<String>> getSearchSuggestions(String query, {int limit = 5}) async {
    if (query.length < 2) return [];
    
    final db = await database;
    final normalizedQuery = _normalizeText(query);
    
    final results = await db.query(
      _tableName,
      columns: ['title'],
      where: 'title_normalized LIKE ?',
      whereArgs: ['$normalizedQuery%'],
      orderBy: 'title_normalized ASC',
      limit: limit,
    );
    
    return results.map((r) => r['title'] as String).toList();
  }

  // Favorites (still using database)
  static Future<List<Lemma>> getFavorites() async {
    final db = await database;
    final results = await db.query(
      _tableName,
      where: 'is_favorite = ?',
      whereArgs: [1],
      orderBy: 'added_to_favorites DESC',
    );
    return results.map((map) => _mapToLemma(map)).toList();
  }

  static Future<void> addToFavorites(Lemma lemma) async {
    final db = await database;
    await db.update(
      _tableName,
      {
        'is_favorite': 1,
        'added_to_favorites': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'title = ?',
      whereArgs: [lemma.title],
    );
  }

  static Future<void> removeFromFavorites(Lemma lemma) async {
    final db = await database;
    await db.update(
      _tableName,
      {
        'is_favorite': 0,
        'added_to_favorites': null,
      },
      where: 'title = ?',
      whereArgs: [lemma.title],
    );
  }

  static Future<bool> isFavorite(Lemma lemma) async {
    final db = await database;
    final results = await db.query(
      _tableName,
      where: 'title = ? AND is_favorite = ?',
      whereArgs: [lemma.title, 1],
    );
    return results.isNotEmpty;
  }

  static Lemma _mapToLemma(Map<String, dynamic> map) {
    return Lemma(
      title: map['title'] as String,
      definition: map['definition'] as String,
      url: map['url'] as String,
      addedToFavorites: map['added_to_favorites'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['added_to_favorites'] as int)
          : null,
    );
  }

  // For getting a single lemma by title (for detail view)
  static Future<Lemma?> getLemmaByTitle(String title) async {
    final db = await database;
    final results = await db.query(
      _tableName,
      where: 'title = ?',
      whereArgs: [title],
      limit: 1,
    );
    
    if (results.isEmpty) return null;
    return _mapToLemma(results.first);
  }
}
