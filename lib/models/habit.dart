import 'dart:convert';

class Habit {
  final String id;
  final String name;
  final String category;
  final List<String> frequency; // e.g. ["Mon","Tue","Wed","Thu","Fri"]
  final String colorHex;
  final String notes;
  final int createdAt;
  final bool isArchived;

  const Habit({
    required this.id,
    required this.name,
    required this.category,
    required this.frequency,
    required this.colorHex,
    this.notes = '',
    required this.createdAt,
    this.isArchived = false,
  });

  bool get isDaily => frequency.length == 7;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'frequency': jsonEncode(frequency),
        'color_hex': colorHex,
        'notes': notes,
        'created_at': createdAt,
        'is_archived': isArchived ? 1 : 0,
      };

  factory Habit.fromMap(Map<String, dynamic> m) => Habit(
        id: m['id'] as String,
        name: m['name'] as String,
        category: m['category'] as String,
        frequency: List<String>.from(jsonDecode(m['frequency'] as String)),
        colorHex: m['color_hex'] as String,
        notes: m['notes'] as String? ?? '',
        createdAt: m['created_at'] as int,
        isArchived: (m['is_archived'] as int) == 1,
      );

  Habit copyWith({
    String? name,
    String? category,
    List<String>? frequency,
    String? colorHex,
    String? notes,
    bool? isArchived,
  }) =>
      Habit(
        id: id,
        name: name ?? this.name,
        category: category ?? this.category,
        frequency: frequency ?? this.frequency,
        colorHex: colorHex ?? this.colorHex,
        notes: notes ?? this.notes,
        createdAt: createdAt,
        isArchived: isArchived ?? this.isArchived,
      );
}
