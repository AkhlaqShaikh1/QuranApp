import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/bookmark.dart';

class DatabaseService {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'quran_app.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE bookmarks(
            id TEXT PRIMARY KEY,
            page INTEGER NOT NULL,
            surah_name TEXT,
            label TEXT,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<List<Bookmark>> getBookmarks() async {
    final db = await database;
    final maps = await db.query('bookmarks', orderBy: 'created_at DESC');
    return maps.map((map) => Bookmark.fromMap(map)).toList();
  }

  Future<void> insertBookmark(Bookmark bookmark) async {
    final db = await database;
    await db.insert(
      'bookmarks',
      bookmark.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteBookmark(String id) async {
    final db = await database;
    await db.delete('bookmarks', where: 'id = ?', whereArgs: [id]);
  }

  Future<bool> isPageBookmarked(int page) async {
    final db = await database;
    final result = await db.query(
      'bookmarks',
      where: 'page = ?',
      whereArgs: [page],
    );
    return result.isNotEmpty;
  }

  Future<Bookmark?> getBookmarkForPage(int page) async {
    final db = await database;
    final result = await db.query(
      'bookmarks',
      where: 'page = ?',
      whereArgs: [page],
    );
    if (result.isEmpty) return null;
    return Bookmark.fromMap(result.first);
  }

  Future<void> deleteBookmarkByPage(int page) async {
    final db = await database;
    await db.delete('bookmarks', where: 'page = ?', whereArgs: [page]);
  }
}
