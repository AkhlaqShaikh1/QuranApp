class DuaCategory {
  final String id;
  final String name;
  final String icon;
  final List<Dua> duas;

  const DuaCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.duas,
  });

  factory DuaCategory.fromMap(Map<String, dynamic> map) {
    return DuaCategory(
      id: map['id'] as String,
      name: map['name'] as String,
      icon: map['icon'] as String,
      duas: (map['duas'] as List).map((d) => Dua.fromMap(d)).toList(),
    );
  }
}

class Dua {
  final String id;
  final String title;
  final String arabic;
  final String transliteration;
  final String translation;
  final String reference;

  const Dua({
    required this.id,
    required this.title,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.reference,
  });

  factory Dua.fromMap(Map<String, dynamic> map) {
    return Dua(
      id: map['id'] as String,
      title: map['title'] as String,
      arabic: map['arabic'] as String,
      transliteration: map['transliteration'] as String,
      translation: map['translation'] as String,
      reference: map['reference'] as String,
    );
  }
}
