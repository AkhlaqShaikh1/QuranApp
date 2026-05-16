import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

class ReadingProgressService {
  final SharedPreferences _prefs;

  ReadingProgressService(this._prefs);

  int get lastPage => _prefs.getInt(AppConstants.lastPageKey) ?? 1;

  int get khatmCount => _prefs.getInt(AppConstants.khatmCountKey) ?? 0;

  Future<void> saveLastPage(int page) async {
    await _prefs.setInt(AppConstants.lastPageKey, page);
  }

  Future<void> incrementKhatmCount() async {
    await _prefs.setInt(AppConstants.khatmCountKey, khatmCount + 1);
  }
}
