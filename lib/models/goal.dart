class Goal {
  final String id;
  final String title;
  final String description;
  final String? targetDate;
  final bool isCompleted;
  final int createdAt;

  const Goal({
    required this.id,
    required this.title,
    this.description = '',
    this.targetDate,
    this.isCompleted = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'target_date': targetDate,
        'is_completed': isCompleted ? 1 : 0,
        'created_at': createdAt,
      };

  factory Goal.fromMap(Map<String, dynamic> m) => Goal(
        id: m['id'] as String,
        title: m['title'] as String,
        description: m['description'] as String? ?? '',
        targetDate: m['target_date'] as String?,
        isCompleted: (m['is_completed'] as int) == 1,
        createdAt: m['created_at'] as int,
      );

  Goal copyWith({
    String? title,
    String? description,
    String? targetDate,
    bool? isCompleted,
  }) =>
      Goal(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        targetDate: targetDate ?? this.targetDate,
        isCompleted: isCompleted ?? this.isCompleted,
        createdAt: createdAt,
      );
}
