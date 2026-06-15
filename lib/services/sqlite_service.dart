/* SqliteService: low-level SQLite database operations.
   Singleton pattern ensures single DB connection across the app.
   Provides basic CRUD operations that return deserialized objects. */
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../utils/app_constants.dart';

class SqliteService {
  SqliteService._();
  static final SqliteService instance = SqliteService._();

  Database? _db;

  Future<void> init() async {
    if (_db != null) return;
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);
    _db = await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cached_courses (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        last_synced INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cached_topics (
        id TEXT PRIMARY KEY,
        course_id TEXT NOT NULL,
        data TEXT NOT NULL,
        last_synced INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cached_groups (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        last_synced INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cached_notifications (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL,
        is_read INTEGER DEFAULT 0,
        last_synced INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS current_user (
        id TEXT PRIMARY KEY,
        data TEXT NOT NULL
      )
    ''');
  }

  Future<T?> query<T>(
    String table,
    String id,
    T Function(Map<String, dynamic>) fromMap,
  ) async {
    if (_db == null) return null;
    final results = await _db!.query(
      table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;
    final row = Map<String, dynamic>.from(results.first);
    // Remove meta fields before passing to fromMap
    row.remove('last_synced');
    row.remove('course_id');
    row.remove('is_read');
    return fromMap(row);
  }

  Future<List<T>> queryAll<T>(
    String table,
    T Function(Map<String, dynamic>) fromMap,
  ) async {
    if (_db == null) return [];
    final results = await _db!.query(table, orderBy: 'last_synced DESC');
    return results.map((row) {
      final map = Map<String, dynamic>.from(row);
      map.remove('last_synced');
      map.remove('course_id');
      map.remove('is_read');
      return fromMap(map);
    }).toList();
  }

  Future<void> upsert(String table, String id, Map<String, dynamic> data) async {
    if (_db == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final row = {'id': id, 'data': data['data'] ?? data, 'last_synced': now};
    await _db!.insert(
      table,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> delete(String table, String id) async {
    if (_db == null) return;
    await _db!.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearTable(String table) async {
    if (_db == null) return;
    await _db!.delete(table);
  }

  Future<void> close() async {
    if (_db == null) return;
    await _db!.close();
    _db = null;
  }
}
