import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../shared/models/bookmark.dart';
import '../../../shared/services/database_service.dart';

class BookmarkProvider extends ChangeNotifier {
  final DatabaseService _databaseService;
  List<Bookmark> _bookmarks = [];
  final Set<int> _bookmarkedPages = {};

  BookmarkProvider(this._databaseService);

  List<Bookmark> get bookmarks => _bookmarks;

  bool isPageBookmarked(int page) => _bookmarkedPages.contains(page);

  Future<void> loadBookmarks() async {
    _bookmarks = await _databaseService.getBookmarks();
    _bookmarkedPages.clear();
    for (final b in _bookmarks) {
      _bookmarkedPages.add(b.page);
    }
    notifyListeners();
  }

  Future<void> toggleBookmark(int page, {String? surahName}) async {
    if (_bookmarkedPages.contains(page)) {
      await _databaseService.deleteBookmarkByPage(page);
    } else {
      final bookmark = Bookmark(
        id: const Uuid().v4(),
        page: page,
        surahName: surahName,
        createdAt: DateTime.now(),
      );
      await _databaseService.insertBookmark(bookmark);
    }
    await loadBookmarks();
  }

  Future<void> deleteBookmark(String id) async {
    await _databaseService.deleteBookmark(id);
    await loadBookmarks();
  }
}
