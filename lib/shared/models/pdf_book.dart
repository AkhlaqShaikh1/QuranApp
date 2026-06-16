class PdfBook {
  final String id;
  final String name;
  final String filePath;
  final int totalPages;
  final int lastReadPage;
  final DateTime addedAt;

  const PdfBook({
    required this.id,
    required this.name,
    required this.filePath,
    required this.totalPages,
    this.lastReadPage = 1,
    required this.addedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'file_path': filePath,
      'total_pages': totalPages,
      'last_read_page': lastReadPage,
      'added_at': addedAt.toIso8601String(),
    };
  }

  factory PdfBook.fromMap(Map<String, dynamic> map) {
    return PdfBook(
      id: map['id'] as String,
      name: map['name'] as String,
      filePath: map['file_path'] as String,
      totalPages: map['total_pages'] as int,
      lastReadPage: map['last_read_page'] as int? ?? 1,
      addedAt: DateTime.parse(map['added_at'] as String),
    );
  }

  PdfBook copyWith({
    String? name,
    int? lastReadPage,
  }) {
    return PdfBook(
      id: id,
      name: name ?? this.name,
      filePath: filePath,
      totalPages: totalPages,
      lastReadPage: lastReadPage ?? this.lastReadPage,
      addedAt: addedAt,
    );
  }
}
