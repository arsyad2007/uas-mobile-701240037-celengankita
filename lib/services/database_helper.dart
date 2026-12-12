import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/goal.dart';
import '../models/saving_entry.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();
  static Database? _db;

  Future<Database> get database async => _db ??= await _init();

  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'celengan_ku.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE goals(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            target_amount INTEGER NOT NULL,
            deadline TEXT NOT NULL,
            note TEXT,
            created_at TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE entries(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            goal_id INTEGER NOT NULL,
            amount INTEGER NOT NULL,
            type TEXT NOT NULL,
            date TEXT NOT NULL,
            note TEXT,
            FOREIGN KEY (goal_id) REFERENCES goals(id) ON DELETE CASCADE
          )''');
      },
    );
  }

  // ---------- CRUD Goal ----------
  Future<int> insertGoal(Goal g) async =>
      (await database).insert('goals', g.toMap());

  Future<List<Goal>> getGoals() async {
    final rows = await (await database).rawQuery('''
      SELECT g.*, COALESCE(SUM(
        CASE WHEN e.type = 'deposit' THEN e.amount ELSE -e.amount END
      ), 0) AS saved
      FROM goals g
      LEFT JOIN entries e ON e.goal_id = g.id
      GROUP BY g.id
      ORDER BY g.deadline ASC''');
    return rows.map(Goal.fromMap).toList();
  }

  Future<int> updateGoal(Goal g) async => (await database)
      .update('goals', g.toMap(), where: 'id = ?', whereArgs: [g.id]);

  Future<int> deleteGoal(int id) async =>
      (await database).delete('goals', where: 'id = ?', whereArgs: [id]);

  // ---------- Setoran / penarikan ----------
  Future<int> insertEntry(SavingEntry e) async =>
      (await database).insert('entries', e.toMap());

  Future<List<SavingEntry>> getEntries(int goalId) async {
    final rows = await (await database).query('entries',
        where: 'goal_id = ?', whereArgs: [goalId], orderBy: 'date DESC');
    return rows.map(SavingEntry.fromMap).toList();
  }

  Future<int> deleteEntry(int id) async =>
      (await database).delete('entries', where: 'id = ?', whereArgs: [id]);
}