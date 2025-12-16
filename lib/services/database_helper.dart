import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user.dart';
import '../models/experience.dart';
import '../models/education.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('portfolio.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getApplicationDocumentsDirectory();
    final path = join(dbPath.path, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onConfigure: _onConfigure, // Enable Foreign Keys
    );
  }

  Future _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textTypeNullable = 'TEXT';
    const intType = 'INTEGER NOT NULL';

    await db.execute('''
CREATE TABLE users (
  id $idType,
  name $textType,
  email $textType,
  dob $textType,
  gender $textType,
  hobby $textType,
  bio $textType,
  photoPath $textTypeNullable,
  password $textType
)
''');

    await db.execute('''
CREATE TABLE experience (
  id $idType,
  userId $intType,
  companyName $textType,
  years $textType,
  description $textType,
  FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
)
''');

    await db.execute('''
CREATE TABLE education (
  id $idType,
  userId $intType,
  schoolName $textType,
  years $textType,
  degree $textType,
  FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
)
''');
  }

  // User CRUD
  Future<User> createUser(User user) async {
    final db = await instance.database;
    final id = await db.insert('users', user.toMap());
    return User(
      id: id,
      name: user.name,
      email: user.email,
      dob: user.dob,
      gender: user.gender,
      hobby: user.hobby,
      bio: user.bio,
      photoPath: user.photoPath,
      password: user.password,
    );
  }

  Future<User?> getUser(int id) async {
    final db = await instance.database;
    final maps = await db.query(
      'users',
      columns: [
        'id',
        'name',
        'email',
        'dob',
        'gender',
        'hobby',
        'bio',
        'photoPath',
        'password',
      ],
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    } else {
      return null;
    }
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    } else {
      return null;
    }
  }

  Future<int> updateUser(User user) async {
    final db = await instance.database;
    return db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  // Experience CRUD
  Future<List<Experience>> getExperience(int userId) async {
    final db = await instance.database;
    final result = await db.query(
      'experience',
      where: 'userId = ?',
      whereArgs: [userId],
    );
    return result.map((json) => Experience.fromMap(json)).toList();
  }

  // Transaction for Experience
  Future<void> replaceExperiences(
    int userId,
    List<Experience> experiences,
  ) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      await txn.delete('experience', where: 'userId = ?', whereArgs: [userId]);
      for (var exp in experiences) {
        // Ensure userId is correctly set
        final expMap = exp.toMap();
        expMap['userId'] = userId;
        // Remove ID if present to ensure new ID generation or let autoincrement handle it
        expMap.remove('id');

        await txn.insert('experience', expMap);
      }
    });
  }

  // Education CRUD
  Future<List<Education>> getEducation(int userId) async {
    final db = await instance.database;
    final result = await db.query(
      'education',
      where: 'userId = ?',
      whereArgs: [userId],
    );
    return result.map((json) => Education.fromMap(json)).toList();
  }

  // Transaction for Education
  Future<void> replaceEducations(int userId, List<Education> educations) async {
    final db = await instance.database;
    await db.transaction((txn) async {
      await txn.delete('education', where: 'userId = ?', whereArgs: [userId]);
      for (var edu in educations) {
        final eduMap = edu.toMap();
        eduMap['userId'] = userId;
        eduMap.remove('id');

        await txn.insert('education', eduMap);
      }
    });
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
