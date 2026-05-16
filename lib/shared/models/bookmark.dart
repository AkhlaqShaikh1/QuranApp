class Bookmark {
  final String id;
  final int page;
  final String? surahName;
  final String? label;
  final DateTime createdAt;

  const Bookmark({
    required this.id,
    required this.page,
    this.surahName,
    this.label,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'page': page,
      'surah_name': surahName,
      'label': label,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Bookmark.fromMap(Map<String, dynamic> map) {
    return Bookmark(
      id: map['id'] as String,
      page: map['page'] as int,
      surahName: map['surah_name'] as String?,
      label: map['label'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
