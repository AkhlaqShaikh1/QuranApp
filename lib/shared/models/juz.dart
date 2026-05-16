class Juz {
  final int id;
  final String nameAr;
  final String nameEn;
  final int startPage;
  final int startSurah;
  final int startVerse;

  const Juz({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.startPage,
    required this.startSurah,
    required this.startVerse,
  });

  factory Juz.fromJson(Map<String, dynamic> json) {
    return Juz(
      id: json['id'] as int,
      nameAr: json['name_ar'] as String,
      nameEn: json['name_en'] as String,
      startPage: json['start_page'] as int,
      startSurah: json['start_surah'] as int,
      startVerse: json['start_verse'] as int,
    );
  }
}
