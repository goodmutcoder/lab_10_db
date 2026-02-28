class Todo {
  final String id;
  final String title;
  final String notes;
  final bool done;
  final int createdAtMs;

  const Todo({
    required this.id,
    required this.title,
    required this.notes,
    required this.done,
    required this.createdAtMs,
  });

  Todo copyWith({
    String? title,
    String? notes,
    bool? done,
  }) {
    return Todo(
      id: id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      done: done ?? this.done,
      createdAtMs: createdAtMs,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'notes': notes,
        'done': done,
        'createdAtMs': createdAtMs,
      };

  static Todo fromJson(Map<String, dynamic> json) {
    return Todo(
      id: json['id'] as String,
      title: (json['title'] as String?) ?? '',
      notes: (json['notes'] as String?) ?? '',
      done: (json['done'] as bool?) ?? false,
      createdAtMs: (json['createdAtMs'] as int?) ?? 0,
    );
    }
}