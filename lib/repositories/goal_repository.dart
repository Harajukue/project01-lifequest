import '../database/database_helper.dart';
import '../models/goal.dart';
import 'package:sqflite/sqflite.dart';

class GoalRepository {
  final _db = DatabaseHelper.instance;

  Future<void> insert(Goal goal) async {
    final db = await _db.database;
    await db.insert('goals', goal.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Goal>> getAll() async {
    final db = await _db.database;
    final rows =
        await db.query('goals', orderBy: 'is_completed ASC, created_at DESC');
    return rows.map(Goal.fromMap).toList();
  }

  Future<void> update(Goal goal) async {
    final db = await _db.database;
    await db.update('goals', goal.toMap(),
        where: 'id = ?', whereArgs: [goal.id]);
  }

  Future<void> delete(String id) async {
    final db = await _db.database;
    await db.delete('goals', where: 'id = ?', whereArgs: [id]);
  }
}
