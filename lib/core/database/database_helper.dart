
import 'dart:convert';
import 'dart:math';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:crypto/crypto.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('student_planner.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, fileName);

    return await openDatabase(
      path,
      version: 5,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // CREATE DATABASE TABLES
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        dueDate TEXT,
        isCompleted INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await _createSchedulesTable(db);
    await _createAssignmentsTable(db);
    await _createSubjectsTable(db);
    await _createUsersTable(db);
  }

  // DATABASE UPGRADES
  Future<void> _upgradeDB(
      Database db,
      int oldVersion,
      int newVersion,
      ) async {
    if (oldVersion < 2) {
      await _createSchedulesTable(db);
    }

    if (oldVersion < 3) {
      await _createAssignmentsTable(db);
    }

    if (oldVersion < 4) {
      await _createSubjectsTable(db);
    }

    if (oldVersion < 5) {
      await _createUsersTable(db);
    }
  }

  // SCHEDULE TABLE
  Future<void> _createSchedulesTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS schedules (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subject TEXT NOT NULL,
        day TEXT NOT NULL,
        startTime TEXT NOT NULL,
        endTime TEXT NOT NULL,
        room TEXT NOT NULL
      )
    ''');
  }

  // ASSIGNMENTS TABLE
  Future<void> _createAssignmentsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS assignments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        subject TEXT NOT NULL,
        dueDate TEXT NOT NULL,
        isCompleted INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // SUBJECTS TABLE
  Future<void> _createSubjectsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS subjects (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        teacher TEXT NOT NULL,
        description TEXT NOT NULL
      )
    ''');
  }

  // USERS TABLE
  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        passwordHash TEXT NOT NULL,
        salt TEXT NOT NULL
      )
    ''');
  }

  // TASK METHODS
  Future<int> insertTask(Map<String, dynamic> task) async {
    final db = await database;

    return await db.insert(
      'tasks',
      task,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getTasks() async {
    final db = await database;

    return await db.query(
      'tasks',
      orderBy: 'dueDate ASC',
    );
  }

  Future<int> updateTask(
      int id,
      Map<String, dynamic> task,
      ) async {
    final db = await database;

    return await db.update(
      'tasks',
      task,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await database;

    return await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // SCHEDULE METHODS
  Future<int> insertSchedule(
      Map<String, dynamic> schedule,
      ) async {
    final db = await database;

    return await db.insert(
      'schedules',
      schedule,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getSchedules() async {
    final db = await database;

    return await db.query(
      'schedules',
      orderBy: 'id DESC',
    );
  }

  Future<int> updateSchedule(
      int id,
      Map<String, dynamic> schedule,
      ) async {
    final db = await database;

    return await db.update(
      'schedules',
      schedule,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteSchedule(int id) async {
    final db = await database;

    return await db.delete(
      'schedules',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ASSIGNMENT METHODS
  Future<int> insertAssignment(
      Map<String, dynamic> assignment,
      ) async {
    final db = await database;

    return await db.insert(
      'assignments',
      assignment,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getAssignments() async {
    final db = await database;

    return await db.query(
      'assignments',
      orderBy: 'dueDate ASC',
    );
  }

  Future<int> updateAssignment(
      int id,
      Map<String, dynamic> assignment,
      ) async {
    final db = await database;

    return await db.update(
      'assignments',
      assignment,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAssignment(int id) async {
    final db = await database;

    return await db.delete(
      'assignments',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // SUBJECT METHODS
  Future<int> insertSubject(
      Map<String, dynamic> subject,
      ) async {
    final db = await database;

    return await db.insert(
      'subjects',
      subject,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getSubjects() async {
    final db = await database;

    return await db.query(
      'subjects',
      orderBy: 'name ASC',
    );
  }

  Future<int> updateSubject(
      int id,
      Map<String, dynamic> subject,
      ) async {
    final db = await database;

    return await db.update(
      'subjects',
      subject,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteSubject(int id) async {
    final db = await database;

    return await db.delete(
      'subjects',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // AUTHENTICATION METHODS

  // GENERATE RANDOM SALT
  String _generateSalt() {
    final random = Random.secure();

    final bytes = List<int>.generate(
      32,
          (_) => random.nextInt(256),
    );

    return base64UrlEncode(bytes);
  }

  // HASH PASSWORD
  String _hashPassword(String password, String salt) {
    return sha256
        .convert(utf8.encode('$salt:$password'))
        .toString();
  }

  // REGISTER USER
  Future<int> registerUser(
      String name,
      String email,
      String password,
      ) async {
    final db = await database;

    final salt = _generateSalt();
    final passwordHash = _hashPassword(password, salt);

    return await db.insert(
      'users',
      {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'passwordHash': passwordHash,
        'salt': salt,
      },
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  // LOGIN USER
  Future<Map<String, dynamic>?> authenticateUser(
      String email,
      String password,
      ) async {
    final db = await database;

    final users = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    if (users.isEmpty) {
      return null;
    }

    final user = users.first;

    final salt = user['salt'] as String;
    final savedHash = user['passwordHash'] as String;

    final enteredHash = _hashPassword(password, salt);

    if (savedHash != enteredHash) {
      return null;
    }

    return {
      'id': user['id'],
      'name': user['name'],
      'email': user['email'],
    };
  }

  // UPDATE USER NAME
  Future<int> updateUserName(
      int userId,
      String newName,
      ) async {
    final db = await database;

    return await db.update(
      'users',
      {
        'name': newName.trim(),
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // CHANGE USER PASSWORD
  Future<bool> changeUserPassword(
      int userId,
      String currentPassword,
      String newPassword,
      ) async {
    final db = await database;

    final users = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (users.isEmpty) {
      return false;
    }

    final user = users.first;

    final savedSalt = user['salt'] as String;
    final savedHash = user['passwordHash'] as String;

    // VERIFY CURRENT PASSWORD
    final enteredHash = _hashPassword(
      currentPassword,
      savedSalt,
    );

    if (savedHash != enteredHash) {
      return false;
    }

    // GENERATE NEW SALT AND HASH
    final newSalt = _generateSalt();

    final newHash = _hashPassword(
      newPassword,
      newSalt,
    );

    // UPDATE PASSWORD IN DATABASE
    final updatedRows = await db.update(
      'users',
      {
        'passwordHash': newHash,
        'salt': newSalt,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );

    return updatedRows > 0;
  }

  // FORGOT PASSWORD / RESET PASSWORD
  Future<bool> resetPassword(
      String email,
      String newPassword,
      ) async {
    final db = await database;

    // FIND USER BY EMAIL
    final users = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );

    if (users.isEmpty) {
      return false;
    }

    final userId = users.first['id'] as int;

    // GENERATE NEW SALT AND HASH
    final newSalt = _generateSalt();

    final newHash = _hashPassword(
      newPassword,
      newSalt,
    );

    // UPDATE PASSWORD
    final updatedRows = await db.update(
      'users',
      {
        'passwordHash': newHash,
        'salt': newSalt,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );

    return updatedRows > 0;
  }

  // CLOSE DATABASE
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
