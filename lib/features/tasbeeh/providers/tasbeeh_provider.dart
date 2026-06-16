import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../../../shared/models/tasbeeh.dart';
import '../../../shared/services/database_service.dart';

class TasbeehProvider extends ChangeNotifier {
  final DatabaseService _databaseService;
  List<Tasbeeh> _tasbeehs = [];

  TasbeehProvider(this._databaseService);

  List<Tasbeeh> get tasbeehs => _tasbeehs;

  Future<void> loadTasbeehs() async {
    _tasbeehs = await _databaseService.getTasbeehs();
    if (_tasbeehs.isEmpty) {
      await _createDefaults();
    }
    notifyListeners();
  }

  Future<void> _createDefaults() async {
    final defaults = [
      Tasbeeh(
        id: const Uuid().v4(),
        name: 'SubhanAllah',
        arabic: 'سُبْحَانَ اللَّهِ',
        target: 33,
        createdAt: DateTime.now(),
      ),
      Tasbeeh(
        id: const Uuid().v4(),
        name: 'Alhamdulillah',
        arabic: 'الْحَمْدُ لِلَّهِ',
        target: 33,
        createdAt: DateTime.now(),
      ),
      Tasbeeh(
        id: const Uuid().v4(),
        name: 'Allahu Akbar',
        arabic: 'اللَّهُ أَكْبَرُ',
        target: 34,
        createdAt: DateTime.now(),
      ),
      Tasbeeh(
        id: const Uuid().v4(),
        name: 'La ilaha illAllah',
        arabic: 'لَا إِلَهَ إِلَّا اللَّهُ',
        target: 100,
        createdAt: DateTime.now(),
      ),
      Tasbeeh(
        id: const Uuid().v4(),
        name: 'Astaghfirullah',
        arabic: 'أَسْتَغْفِرُ اللَّهَ',
        target: 100,
        createdAt: DateTime.now(),
      ),
    ];

    for (final t in defaults) {
      await _databaseService.insertTasbeeh(t);
    }
    _tasbeehs = defaults;
  }

  Future<void> increment(String id) async {
    final index = _tasbeehs.indexWhere((t) => t.id == id);
    if (index != -1) {
      final newCount = _tasbeehs[index].count + 1;
      _tasbeehs[index] = _tasbeehs[index].copyWith(count: newCount);
      notifyListeners();
      await _databaseService.updateTasbeehCount(id, newCount);
    }
  }

  Future<void> resetCount(String id) async {
    final index = _tasbeehs.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tasbeehs[index] = _tasbeehs[index].copyWith(count: 0);
      notifyListeners();
      await _databaseService.updateTasbeehCount(id, 0);
    }
  }

  Future<void> addTasbeeh(String name, {String? arabic, int target = 33}) async {
    final tasbeeh = Tasbeeh(
      id: const Uuid().v4(),
      name: name,
      arabic: arabic,
      target: target,
      createdAt: DateTime.now(),
    );
    await _databaseService.insertTasbeeh(tasbeeh);
    _tasbeehs.insert(0, tasbeeh);
    notifyListeners();
  }

  Future<void> deleteTasbeeh(String id) async {
    await _databaseService.deleteTasbeeh(id);
    _tasbeehs.removeWhere((t) => t.id == id);
    notifyListeners();
  }
}
