import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/services/reading_progress_service.dart';
import '../../../shared/services/quran_data_service.dart';
import '../../../shared/models/surah.dart';
import '../../../shared/models/juz.dart';

class ReaderProvider extends ChangeNotifier {
  final ReadingProgressService _progressService;
  final QuranDataService _quranDataService;

  int _currentPage = 1;
  bool _showOverlay = true;
  bool _justCompletedKhatm = false;

  ReaderProvider(this._progressService, this._quranDataService) {
    _currentPage = _progressService.lastPage;
  }

  int get currentPage => _currentPage;
  bool get showOverlay => _showOverlay;
  int get totalPages => AppConstants.totalPages;
  int get khatmCount => _progressService.khatmCount;
  bool get justCompletedKhatm => _justCompletedKhatm;

  Surah? get currentSurah => _quranDataService.getSurahForPage(_currentPage);
  Juz? get currentJuz => _quranDataService.getJuzForPage(_currentPage);

  void setPage(int page) {
    if (page >= 1 && page <= AppConstants.totalPages) {
      _currentPage = page;
      _progressService.saveLastPage(page);

      if (page == AppConstants.totalPages) {
        _progressService.incrementKhatmCount();
        _justCompletedKhatm = true;
      } else {
        _justCompletedKhatm = false;
      }

      notifyListeners();
    }
  }

  void clearKhatmFlag() {
    _justCompletedKhatm = false;
  }

  void toggleOverlay() {
    _showOverlay = !_showOverlay;
    notifyListeners();
  }

  void nextPage() => setPage(_currentPage + 1);
  void previousPage() => setPage(_currentPage - 1);
}
