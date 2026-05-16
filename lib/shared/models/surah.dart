class Surah {
  final int id;
  final String nameAr;
  final String nameEn;
  final String nameTranslation;
  final int verses;
  final int startPage;
  final String revelationType;
  final int juz;

  const Surah({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.nameTranslation,
    required this.verses,
    required this.startPage,
    required this.revelationType,
    required this.juz,
  });

  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      id: json['id'] as int,
      nameAr: json['name_ar'] as String,
      nameEn: json['name_en'] as String,
      nameTranslation: json['name_translation'] as String,
      verses: json['verses'] as int,
      startPage: json['start_page'] as int,
      revelationType: json['revelation_type'] as String,
      juz: json['juz'] as int,
    );
  }
}
