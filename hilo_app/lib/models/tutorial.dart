class Tutorial {
  final int? id;
  final String title;
  final String content;
  final DateTime createdAt;

  Tutorial({this.id, required this.title, required this.content, DateTime? createdAt})
      : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'content': content,
        'created_at': createdAt.toIso8601String(),
      };

  factory Tutorial.fromMap(Map<String, dynamic> m) => Tutorial(
        id: m['id'] as int?,
        title: m['title'] as String,
        content: m['content'] as String,
        createdAt: DateTime.tryParse('${m['created_at']}') ?? DateTime.now(),
      );
}
