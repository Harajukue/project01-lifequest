class Completion {
  final String id;
  final String habitId;
  final String completedDate; // ISO 8601: "2026-03-10"
  final String notes;

  const Completion({
    required this.id,
    required this.habitId,
    required this.completedDate,
    this.notes = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'habit_id': habitId,
        'completed_date': completedDate,
        'notes': notes,
      };

  factory Completion.fromMap(Map<String, dynamic> m) => Completion(
        id: m['id'] as String,
        habitId: m['habit_id'] as String,
        completedDate: m['completed_date'] as String,
        notes: m['notes'] as String? ?? '',
      );
}
