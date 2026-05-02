import '../database/database_helper.dart';
import '../models/completion.dart';

class CompletionRepository {
  final _db = DatabaseHelper.instance;

  Future<void> insert(Completion c) async {
    final db = await _db.database;
    try {
      await db.insert('completions', c.toMap());
    } catch (_) {
      // Already completed today — ignore duplicate.
    }
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('completions', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteByHabitAndDate(String habitId, String date) async {
    final db = await _db.database;
    await db.delete('completions',
        where: 'habit_id = ? AND completed_date = ?',
        whereArgs: [habitId, date]);
  }

  Future<List<Completion>> getForHabit(String habitId) async {
    final db = await _db.database;
    final rows = await db.query(
      'completions',
      where: 'habit_id = ?',
      whereArgs: [habitId],
      orderBy: 'completed_date DESC',
    );
    return rows.map(Completion.fromMap).toList();
  }

  Future<bool> isCompletedToday(String habitId, String today) async {
    final db = await _db.database;
    final rows = await db.query(
      'completions',
      where: 'habit_id = ? AND completed_date = ?',
      whereArgs: [habitId, today],
    );
    return rows.isNotEmpty;
  }

  Future<List<Completion>> getInRange(
      String habitId, String from, String to) async {
    final db = await _db.database;
    final rows = await db.query(
      'completions',
      where:
          'habit_id = ? AND completed_date >= ? AND completed_date <= ?',
      whereArgs: [habitId, from, to],
      orderBy: 'completed_date ASC',
    );
    return rows.map(Completion.fromMap).toList();
  }
}
