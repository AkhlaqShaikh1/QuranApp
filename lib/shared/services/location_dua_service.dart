import 'dart:convert';
import 'dart:math';
import 'package:geolocator/geolocator.dart';
import 'package:home_widget/home_widget.dart';
import '../models/dua.dart';
import 'dua_service.dart';

class LocationDuaService {
  static const _kaabaLat = 21.4225;
  static const _kaabaLng = 39.8262;
  static const _nabawiLat = 24.4672;
  static const _nabawiLng = 39.6112;

  static const _haramRadiusKm = 1.5;
  static const _cityRadiusKm = 30.0;

  final DuaService _duaService;

  LocationDuaService(this._duaService);

  String detectZone(double lat, double lng) {
    final distKaaba = _distanceKm(lat, lng, _kaabaLat, _kaabaLng);
    final distNabawi = _distanceKm(lat, lng, _nabawiLat, _nabawiLng);

    if (distKaaba <= _haramRadiusKm) return 'haram';
    if (distNabawi <= _haramRadiusKm) return 'madinah_haram';
    if (distKaaba <= _cityRadiusKm) return 'makkah';
    if (distNabawi <= _cityRadiusKm) return 'madinah';
    return 'general';
  }

  List<Dua> getDuasForZone(String zone) {
    final categories = _duaService.categories;
    final List<Dua> result = [];

    switch (zone) {
      case 'haram':
        result.addAll(_duasFromCategory(categories, 'masjid'));
        result.addAll(_duasFromCategory(categories, 'umrah_tawaf'));
        result.addAll(_duasFromCategory(categories, 'umrah_sai'));
        result.addAll(_duasFromCategory(categories, 'umrah_talbiyah'));
      case 'madinah_haram':
        result.addAll(_duasFromCategory(categories, 'masjid'));
        result.addAll(_duasFromCategory(categories, 'general'));
      case 'makkah':
        result.addAll(_duasFromCategory(categories, 'umrah_talbiyah'));
        result.addAll(_duasFromCategory(categories, 'masjid'));
        result.addAll(_duasFromCategory(categories, 'general'));
      case 'madinah':
        result.addAll(_duasFromCategory(categories, 'masjid'));
        result.addAll(_duasFromCategory(categories, 'general'));
        result.addAll(_duasFromCategory(categories, 'morning_adhkar'));
      default:
        result.addAll(_duasFromCategory(categories, 'morning_adhkar'));
        result.addAll(_duasFromCategory(categories, 'evening_adhkar'));
        result.addAll(_duasFromCategory(categories, 'general'));
    }

    return result;
  }

  String zoneDisplayName(String zone) {
    switch (zone) {
      case 'haram':
        return 'Masjid al-Haram';
      case 'madinah_haram':
        return 'Masjid an-Nabawi';
      case 'makkah':
        return 'Makkah';
      case 'madinah':
        return 'Madinah';
      default:
        return 'Daily Adhkar';
    }
  }

  Future<void> updateWidgetData() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }

      final hasPermission = await Geolocator.checkPermission();
      if (hasPermission == LocationPermission.denied ||
          hasPermission == LocationPermission.deniedForever) {
        await _saveWidgetData('general', getDuasForZone('general'));
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
      );
      final zone = detectZone(position.latitude, position.longitude);
      final duas = getDuasForZone(zone);
      await _saveWidgetData(zone, duas);
    } catch (_) {
      await _saveWidgetData('general', getDuasForZone('general'));
    }
  }

  Future<void> _saveWidgetData(String zone, List<Dua> duas) async {
    await HomeWidget.saveWidgetData('zone', zoneDisplayName(zone));
    await HomeWidget.saveWidgetData('dua_count', duas.length);

    final duaListJson = duas.map((d) => {
      'title': d.title,
      'arabic': d.arabic,
      'translation': d.translation,
    }).toList();
    await HomeWidget.saveWidgetData('duas', json.encode(duaListJson));

    await HomeWidget.updateWidget(
      androidName: 'DuaWidgetProvider',
    );
  }

  List<Dua> _duasFromCategory(List<DuaCategory> categories, String id) {
    final cat = categories.where((c) => c.id == id);
    if (cat.isEmpty) return [];
    return cat.first.duas;
  }

  static double _distanceKm(double lat1, double lon1, double lat2, double lon2) {
    const earthRadius = 6371.0;
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  static double _toRad(double deg) => deg * pi / 180;
}
