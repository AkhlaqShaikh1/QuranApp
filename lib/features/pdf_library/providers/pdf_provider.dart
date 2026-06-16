import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:pdfrx/pdfrx.dart';
import '../../../shared/models/pdf_book.dart';
import '../../../shared/services/database_service.dart';

class PdfProvider extends ChangeNotifier {
  final DatabaseService _databaseService;
  List<PdfBook> _books = [];
  bool _isLoading = false;
  bool _isPicking = false;

  PdfProvider(this._databaseService);

  List<PdfBook> get books => _books;
  bool get isLoading => _isLoading;

  Future<void> loadBooks() async {
    _books = await _databaseService.getPdfBooks();
    notifyListeners();
  }

  Future<PdfBook?> pickAndImportPdf() async {
    if (_isPicking) return null;
    _isPicking = true;

    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.any);

      if (result == null || result.files.isEmpty) return null;
      final pickedFile = result.files.first;
      if (pickedFile.path == null) return null;

      if (!pickedFile.path!.toLowerCase().endsWith('.pdf')) {
        return null;
      }

      _isLoading = true;
      notifyListeners();

      final appDir = await getApplicationDocumentsDirectory();
      final pdfDir = Directory(p.join(appDir.path, 'pdfs'));
      if (!await pdfDir.exists()) {
        await pdfDir.create(recursive: true);
      }

      final id = const Uuid().v4();
      final destPath = p.join(pdfDir.path, '$id.pdf');
      await File(pickedFile.path!).copy(destPath);

      final doc = await PdfDocument.openFile(destPath);
      final pageCount = doc.pages.length;
      doc.dispose();

      final book = PdfBook(
        id: id,
        name: p.basenameWithoutExtension(pickedFile.path!),
        filePath: destPath,
        totalPages: pageCount,
        addedAt: DateTime.now(),
      );

      await _databaseService.insertPdfBook(book);
      _books.insert(0, book);

      return book;
    } on PlatformException {
      return null;
    } finally {
      _isPicking = false;
      _isLoading = false;
      notifyListeners();
    }
  }

  String? get lastError => _lastError;
  String? _lastError;

  Future<PdfBook?> importFromPath(String filePath) async {
    if (!filePath.toLowerCase().endsWith('.pdf')) {
      _lastError = 'Not a PDF file';
      notifyListeners();
      return null;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final appDir = await getApplicationDocumentsDirectory();
      final pdfDir = Directory(p.join(appDir.path, 'pdfs'));
      if (!await pdfDir.exists()) {
        await pdfDir.create(recursive: true);
      }

      final id = const Uuid().v4();
      final destPath = p.join(pdfDir.path, '$id.pdf');
      await File(filePath).copy(destPath);

      final doc = await PdfDocument.openFile(destPath);
      final pageCount = doc.pages.length;
      doc.dispose();

      final book = PdfBook(
        id: id,
        name: p.basenameWithoutExtension(filePath),
        filePath: destPath,
        totalPages: pageCount,
        addedAt: DateTime.now(),
      );

      await _databaseService.insertPdfBook(book);
      _books.insert(0, book);

      return book;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateLastReadPage(String id, int page) async {
    await _databaseService.updatePdfBookLastPage(id, page);
    final index = _books.indexWhere((b) => b.id == id);
    if (index != -1) {
      _books[index] = _books[index].copyWith(lastReadPage: page);
      notifyListeners();
    }
  }

  Future<void> deletePdfBook(PdfBook book) async {
    await _databaseService.deletePdfBook(book.id);
    final file = File(book.filePath);
    if (await file.exists()) {
      await file.delete();
    }
    _books.removeWhere((b) => b.id == book.id);
    notifyListeners();
  }

  Future<void> renamePdfBook(String id, String newName) async {
    final index = _books.indexWhere((b) => b.id == id);
    if (index != -1) {
      _books[index] = _books[index].copyWith(name: newName);
      await _databaseService.insertPdfBook(_books[index]);
      notifyListeners();
    }
  }
}
