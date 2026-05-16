import 'dart:convert';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';
import '../models/surah.dart';
import '../models/juz.dart';

class QuranDataService {
  List<Surah>? _surahs;
  List<Juz>? _juzList;

  Future<void> initialize() async {
    await Future.wait([_loadSurahs(), _loadJuz()]);
  }

  Future<void> _loadSurahs() async {
    final jsonString = await rootBundle.loadString(AppConstants.surahsAssetPath);
    final List<dynamic> jsonList = json.decode(jsonString);
    _surahs = jsonList.map((j) => Surah.fromJson(j)).toList();
  }

  Future<void> _loadJuz() async {
    final jsonString = await rootBundle.loadString(AppConstants.juzAssetPath);
    final List<dynamic> jsonList = json.decode(jsonString);
    _juzList = jsonList.map((j) => Juz.fromJson(j)).toList();
  }

  List<Surah> get surahs => _surahs ?? [];
  List<Juz> get juzList => _juzList ?? [];

  Surah? getSurahForPage(int page) {
    if (_surahs == null || _surahs!.isEmpty) return null;
    Surah? result;
    for (final surah in _surahs!) {
      if (surah.startPage <= page) {
        result = surah;
      } else {
        break;
      }
    }
    return result;
  }

  Juz? getJuzForPage(int page) {
    if (_juzList == null || _juzList!.isEmpty) return null;
    Juz? result;
    for (final juz in _juzList!) {
      if (juz.startPage <= page) {
        result = juz;
      } else {
        break;
      }
    }
    return result;
  }

  List<Surah> searchSurahs(String query) {
    if (_surahs == null) return [];
    final lowerQuery = query.toLowerCase();
    return _surahs!.where((s) {
      return s.nameEn.toLowerCase().contains(lowerQuery) ||
          s.nameAr.contains(query) ||
          s.nameTranslation.toLowerCase().contains(lowerQuery) ||
          s.id.toString() == query;
    }).toList();
  }
}
