import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/expense.dart';
import '../models/salary.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  Database? _database;

  Future<Database> get database async {
    final current = _database;
    if (current != null) return current;

    final directory = await getApplicationDocumentsDirectory();
    final opened = await openDatabase(
      p.join(directory.path, 'catatan_uang.db'),
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
    _database = opened;
    return opened;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount INTEGER NOT NULL,
        date TEXT NOT NULL,
        category TEXT NOT NULL DEFAULT '',
        source TEXT NOT NULL DEFAULT '',
        note TEXT NOT NULL DEFAULT '',
        photo TEXT,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE salary_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        period TEXT NOT NULL,
        source TEXT NOT NULL,
        amount INTEGER NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE allocations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        salary_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        amount INTEGER NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL,
        FOREIGN KEY (salary_id) REFERENCES salary_entries(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('CREATE INDEX expenses_date_idx ON expenses(date)');
    await db.execute('CREATE INDEX salary_entries_period_idx ON salary_entries(period)');
    await db.execute('CREATE INDEX allocations_salary_idx ON allocations(salary_id)');
  }

  Future<String> savePhoto(String sourcePath) async {
    final directory = await getApplicationDocumentsDirectory();
    final photos = Directory(p.join(directory.path, 'bukti'));
    if (!photos.existsSync()) {
      await photos.create(recursive: true);
    }
    final name = '${DateTime.now().microsecondsSinceEpoch}${p.extension(sourcePath)}';
    final target = File(p.join(photos.path, name));
    await File(sourcePath).copy(target.path);
    return target.path;
  }

  Future<void> removePhoto(String path) async {
    final file = File(path);
    if (file.existsSync()) {
      await file.delete();
    }
  }

  Future<int> insertExpense(Expense expense) async {
    final db = await database;
    return db.insert('expenses', expense.toMap());
  }

  Future<List<Expense>> getExpenses() async {
    final db = await database;
    final rows = await db.query('expenses', orderBy: 'date DESC, id DESC');
    return rows.map(Expense.fromMap).toList();
  }

  Future<void> deleteExpense(Expense expense) async {
    final db = await database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [expense.id]);
    final photo = expense.photo;
    if (photo != null) {
      await removePhoto(photo);
    }
  }

  Future<int> insertSalary(SalaryEntry entry) async {
    final db = await database;
    return db.insert('salary_entries', entry.toMap());
  }

  Future<List<SalaryEntry>> getSalaries(String period) async {
    final db = await database;
    final rows = await db.query(
      'salary_entries',
      where: 'period = ?',
      whereArgs: [period],
      orderBy: 'id DESC',
    );
    return rows.map(SalaryEntry.fromMap).toList();
  }

  Future<void> deleteSalary(int id) async {
    final db = await database;
    await db.delete('salary_entries', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> insertAllocation(Allocation allocation) async {
    final db = await database;
    return db.insert('allocations', allocation.toMap());
  }

  Future<List<Allocation>> getAllocations(String period) async {
    final db = await database;
    final rows = await db.rawQuery(
      '''
      SELECT a.id, a.salary_id, a.name, a.amount, a.note, a.created_at
      FROM allocations a
      INNER JOIN salary_entries s ON s.id = a.salary_id
      WHERE s.period = ?
      ORDER BY a.id DESC
      ''',
      [period],
    );
    return rows.map(Allocation.fromMap).toList();
  }

  Future<void> deleteAllocation(int id) async {
    final db = await database;
    await db.delete('allocations', where: 'id = ?', whereArgs: [id]);
  }
}
