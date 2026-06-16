class Tasbeeh {
  final String id;
  final String name;
  final String? arabic;
  final int count;
  final int target;
  final DateTime createdAt;

  const Tasbeeh({
    required this.id,
    required this.name,
    this.arabic,
    this.count = 0,
    this.target = 33,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'arabic': arabic,
      'count': count,
      'target': target,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Tasbeeh.fromMap(Map<String, dynamic> map) {
    return Tasbeeh(
      id: map['id'] as String,
      name: map['name'] as String,
      arabic: map['arabic'] as String?,
      count: map['count'] as int? ?? 0,
      target: map['target'] as int? ?? 33,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Tasbeeh copyWith({
    String? name,
    String? arabic,
    int? count,
    int? target,
  }) {
    return Tasbeeh(
      id: id,
      name: name ?? this.name,
      arabic: arabic ?? this.arabic,
      count: count ?? this.count,
      target: target ?? this.target,
      createdAt: createdAt,
    );
  }
}
