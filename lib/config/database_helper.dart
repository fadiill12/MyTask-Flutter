import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';
import '../models/user_model.dart';
import '../models/tugas_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'mytask.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDatabase,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_lengkap TEXT NOT NULL,
        nis_nip TEXT NOT NULL UNIQUE,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL CHECK (role IN ('guru', 'murid')),
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tugas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        kelas TEXT NOT NULL,
        mata_pelajaran TEXT NOT NULL,
        file_path TEXT NOT NULL,
        file_name TEXT NOT NULL,
        submitted_at TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
        feedback TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('CREATE INDEX idx_username ON users(username)');
    await db.execute('CREATE INDEX idx_nis_nip ON users(nis_nip)');
    await db.execute('CREATE INDEX idx_role ON users(role)');
    await db.execute('CREATE INDEX idx_tugas_user_id ON tugas(user_id)');
    await db.execute('CREATE INDEX idx_tugas_kelas ON tugas(kelas)');
    await db.execute('CREATE INDEX idx_tugas_mata_pelajaran ON tugas(mata_pelajaran)');
    await db.execute('CREATE INDEX idx_tugas_status ON tugas(status)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE tugas (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL,
          kelas TEXT NOT NULL,
          mata_pelajaran TEXT NOT NULL,
          file_path TEXT NOT NULL,
          file_name TEXT NOT NULL,
          submitted_at TEXT NOT NULL,
          status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
          feedback TEXT,
          FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
        )
      ''');

      await db.execute('CREATE INDEX idx_tugas_user_id ON tugas(user_id)');
      await db.execute('CREATE INDEX idx_tugas_kelas ON tugas(kelas)');
      await db.execute('CREATE INDEX idx_tugas_mata_pelajaran ON tugas(mata_pelajaran)');
      await db.execute('CREATE INDEX idx_tugas_status ON tugas(status)');
    }
  }

  String hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha512.convert(bytes);
    return digest.toString();
  }

  Future<int> insertUser(User user) async {
    final db = await database;

    User hashedUser = user.copyWith(
      password: hashPassword(user.password),
    );

    try {
      return await db.insert('users', hashedUser.toMap());
    } catch (e) {
      throw Exception('Error inserting user: $e');
    }
  }

  Future<User?> getUserByUsername(String username) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<User?> getUserByNisNip(String nisNip) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'nis_nip = ?',
      whereArgs: [nisNip],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<User?> authenticateUser(String username, String password) async {
    final db = await database;
    final hashedPassword = hashPassword(password);

    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, hashedPassword],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<List<User>> getAllUsers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('users');
    return List.generate(maps.length, (i) => User.fromMap(maps[i]));
  }

  Future<List<User>> getUsersByRole(String role) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'role = ?',
      whereArgs: [role],
    );
    return List.generate(maps.length, (i) => User.fromMap(maps[i]));
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(int id) async {
    final db = await database;
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<bool> isUsernameExists(String username) async {
    final user = await getUserByUsername(username);
    return user != null;
  }

  Future<bool> isNisNipExists(String nisNip) async {
    final user = await getUserByNisNip(nisNip);
    return user != null;
  }

  Future<int> getUserCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM users');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getUserCountByRole(String role) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM users WHERE role = ?',
      [role],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }


  Future<int> insertTugas(Tugas tugas) async {
    final db = await database;
    try {
      return await db.insert('tugas', tugas.toMap());
    } catch (e) {
      throw Exception('Error inserting tugas: $e');
    }
  }

  Future<List<Tugas>> getTugasByUser(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tugas',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'submitted_at DESC',
    );
    return List.generate(maps.length, (i) => Tugas.fromMap(maps[i]));
  }

  Future<List<Tugas>> getTugasByUserId(int userId) async {
    return await getTugasByUser(userId);
  }

  Future<List<Tugas>> getAllTugas() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tugas',
      orderBy: 'submitted_at DESC',
    );
    return List.generate(maps.length, (i) => Tugas.fromMap(maps[i]));
  }

  Future<List<Tugas>> getTugasByKelas(String kelas) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tugas',
      where: 'kelas = ?',
      whereArgs: [kelas],
      orderBy: 'submitted_at DESC',
    );
    return List.generate(maps.length, (i) => Tugas.fromMap(maps[i]));
  }

  Future<List<Tugas>> getTugasByMataPelajaran(String mataPelajaran) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tugas',
      where: 'mata_pelajaran = ?',
      whereArgs: [mataPelajaran],
      orderBy: 'submitted_at DESC',
    );
    return List.generate(maps.length, (i) => Tugas.fromMap(maps[i]));
  }

  Future<List<Tugas>> getTugasByStatus(String status) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tugas',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'submitted_at DESC',
    );
    return List.generate(maps.length, (i) => Tugas.fromMap(maps[i]));
  }

  Future<int> updateTugasStatus(int id, String status, String? feedback) async {
    final db = await database;
    return await db.update(
      'tugas',
      {
        'status': status,
        'feedback': feedback,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTugas(int id) async {
    final db = await database;
    return await db.delete(
      'tugas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> getTugasCountByUser(int userId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM tugas WHERE user_id = ?',
      [userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<int> getTugasCountByStatus(String status) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) FROM tugas WHERE status = ?',
      [status],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<List<Map<String, dynamic>>> getTugasWithUserInfo() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT 
        t.*,
        u.nama_lengkap,
        u.nis_nip,
        u.username
      FROM tugas t
      JOIN users u ON t.user_id = u.id
      ORDER BY t.submitted_at DESC
    ''');
    return maps;
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}