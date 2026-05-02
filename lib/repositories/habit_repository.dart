import 'package:sqflite/sqflite.dart';
import '../database/database_helper.dart';
import '../models/habit.dart';

class HabitRepository {
  final _db = DatabaseHelper.instance;

  Future<void> insert(Habit habit) async {
    final db = await _db.database;
    await db.insert('habits', habit.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Habit>> getAll({bool includeArchived = false}) async {
    final db = await _db.database;
    final rows = await db.query(
      'habits',
      where: includeArchived ? null : 'is_archived = ?',
      whereArgs: includeArchived ? null : [0],
      orderBy: 'created_at ASC',
    );
    return rows.map(Habit.fromMap).toList();
  }

  Future<Habit?> getById(String id) async {
    final db = await _db.database;
    final rows = await db.query('habits', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Habit.fromMap(rows.first);
  }

  Future<void> update(Habit habit) async {
    final db = await _db.database;
    await db.update('habits', habit.toMap(),
        where: 'id = ?', whereArgs: [habit.id]);
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('habits', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> archive(String id) async {
    final db = await _db.database;
    await db.update('habits', {'is_archived': 1},
        where: 'id = ?', whereArgs: [id]);
  }
}
