import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/dua.dart';

class DuaService {
  List<DuaCategory> _categories = [];

  List<DuaCategory> get categories => _categories;

  Future<void> initialize() async {
    final jsonStr = await rootBundle.loadString('assets/metadata/duas.json');
    final data = json.decode(jsonStr) as Map<String, dynamic>;
    final list = data['categories'] as List;
    _categories = list.map((c) => DuaCategory.fromMap(c)).toList();
  }
}
