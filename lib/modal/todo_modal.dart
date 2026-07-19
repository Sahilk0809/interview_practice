/// Model class representing a single Todo item.
/// Maps directly to the 'todos' table in SQLite database.
class TodoModal {
  final int? id;
  final String title;
  final String description;
  final String date; // format: yyyy-MM-dd
  final bool isCompleted;
  final bool isFavourite;
  final String createdAt;

  TodoModal({
    this.id,
    required this.title,
    this.description = '',
    required this.date,
    this.isCompleted = false,
    this.isFavourite = false,
    required this.createdAt,
  });

  /// Convert TodoModal to Map for database INSERT / UPDATE.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date,
      'is_completed': isCompleted ? 1 : 0,
      'is_favourite': isFavourite ? 1 : 0,
      'created_at': createdAt,
    };
  }

  /// Create TodoModal from a database row (Map).
  factory TodoModal.fromMap(Map<String, dynamic> map) {
    return TodoModal(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      date: map['date'] as String,
      isCompleted: (map['is_completed'] as int) == 1,
      isFavourite: (map['is_favourite'] as int) == 1,
      createdAt: map['created_at'] as String,
    );
  }

  /// Returns a new TodoModal with updated fields (immutable update pattern).
  TodoModal copyWith({
    int? id,
    String? title,
    String? description,
    String? date,
    bool? isCompleted,
    bool? isFavourite,
    String? createdAt,
  }) {
    return TodoModal(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      isCompleted: isCompleted ?? this.isCompleted,
      isFavourite: isFavourite ?? this.isFavourite,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'TodoModal(id: $id, title: $title, date: $date, '
        'isCompleted: $isCompleted, isFavourite: $isFavourite)';
  }
}
