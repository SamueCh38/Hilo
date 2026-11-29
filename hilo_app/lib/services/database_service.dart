import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/tutorial.dart';

/// Base de datos local (SQLite). Aquí vive todo lo que Hilo necesita sin internet.
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'hilo.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
            'CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)');
        await db.execute('''
          CREATE TABLE tutorials(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            created_at TEXT NOT NULL
          )''');
      },
    );
  }

  // ---------- Ajustes (token, perfil, modo oscuro, tamaño de letra...) ----------
  Future<String?> getSetting(String key) async {
    final db = await database;
    final rows =
        await db.query('settings', where: 'key = ?', whereArgs: [key], limit: 1);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert('settings', {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // ---------- Tutoriales ----------
  Future<List<Tutorial>> getTutorials() async {
    final db = await database;
    final rows = await db.query('tutorials', orderBy: 'id DESC');
    return rows.map(Tutorial.fromMap).toList();
  }

  Future<int> insertTutorial(Tutorial t) async {
    final db = await database;
    return db.insert('tutorials', t.toMap()..remove('id'));
  }

  Future<void> deleteTutorial(int id) async {
    final db = await database;
    await db.delete('tutorials', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Migración entre teléfonos ----------
  Future<Map<String, dynamic>> exportAll() async {
    final db = await database;
    final settings = await db.query('settings');
    final tutorials = await db.query('tutorials');
    return {
      'settings': {for (final r in settings) r['key'] as String: r['value'] as String},
      'tutorials': tutorials
          .map((r) => {
                'title': r['title'],
                'content': r['content'],
                'created_at': r['created_at'],
              })
          .toList(),
    };
  }

  Future<void> importAll(Map<String, dynamic> data) async {
    final db = await database;
    final settings = Map<String, dynamic>.from(data['settings'] as Map? ?? {});
    final tutorials = List<dynamic>.from(data['tutorials'] as List? ?? []);
    await db.transaction((txn) async {
      await txn.delete('settings');
      await txn.delete('tutorials');
      for (final e in settings.entries) {
        await txn.insert('settings', {'key': e.key, 'value': '${e.value}'});
      }
      for (final t in tutorials) {
        final m = Map<String, dynamic>.from(t as Map);
        await txn.insert('tutorials', {
          'title': '${m['title']}',
          'content': '${m['content']}',
          'created_at': '${m['created_at'] ?? DateTime.now().toIso8601String()}',
        });
      }
    });
  }
}
