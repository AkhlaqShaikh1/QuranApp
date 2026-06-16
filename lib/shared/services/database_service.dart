import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/bookmark.dart';
import '../models/pdf_book.dart';
import '../models/tasbeeh.dart';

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
      version: 3,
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
        await _createPdfBooksTable(db);
        await _createTasbeehTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createPdfBooksTable(db);
        }
        if (oldVersion < 3) {
          await _createTasbeehTable(db);
        }
      },
    );
  }

  static Future<void> _createPdfBooksTable(Database db) async {
    await db.execute('''
      CREATE TABLE pdf_books(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        file_path TEXT NOT NULL,
        total_pages INTEGER NOT NULL,
        last_read_page INTEGER NOT NULL DEFAULT 1,
        added_at TEXT NOT NULL
      )
    ''');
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

  // PDF Books

  Future<List<PdfBook>> getPdfBooks() async {
    final db = await database;
    final maps = await db.query('pdf_books', orderBy: 'added_at DESC');
    return maps.map((map) => PdfBook.fromMap(map)).toList();
  }

  Future<void> insertPdfBook(PdfBook book) async {
    final db = await database;
    await db.insert(
      'pdf_books',
      book.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updatePdfBookLastPage(String id, int page) async {
    final db = await database;
    await db.update(
      'pdf_books',
      {'last_read_page': page},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deletePdfBook(String id) async {
    final db = await database;
    await db.delete('pdf_books', where: 'id = ?', whereArgs: [id]);
  }

  // Tasbeeh

  static Future<void> _createTasbeehTable(Database db) async {
    await db.execute('''
      CREATE TABLE tasbeeh(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        arabic TEXT,
        count INTEGER NOT NULL DEFAULT 0,
        target INTEGER NOT NULL DEFAULT 33,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<List<Tasbeeh>> getTasbeehs() async {
    final db = await database;
    final maps = await db.query('tasbeeh', orderBy: 'created_at DESC');
    return maps.map((map) => Tasbeeh.fromMap(map)).toList();
  }

  Future<void> insertTasbeeh(Tasbeeh tasbeeh) async {
    final db = await database;
    await db.insert(
      'tasbeeh',
      tasbeeh.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateTasbeehCount(String id, int count) async {
    final db = await database;
    await db.update(
      'tasbeeh',
      {'count': count},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteTasbeeh(String id) async {
    final db = await database;
    await db.delete('tasbeeh', where: 'id = ?', whereArgs: [id]);
  }
}
