import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../Model/contact.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('contacts.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE contacts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL,
        address TEXT NOT NULL,
        isFavorite INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      try {
        await db.execute(
          'ALTER TABLE contacts ADD COLUMN isFavorite INTEGER NOT NULL DEFAULT 0',
        );
      } catch (e) {
        // Column already exists
      }
    }
  }

  Future<int> insertContact(Contact contact) async {
    final db = await database;

    return await db.insert('contacts', {
      'name': contact.name,
      'phone': contact.phone,
      'email': contact.email,
      'address': contact.address,
      'isFavorite': contact.isFavorite ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Contact>> getContacts() async {
    final db = await database;

    final result = await db.query('contacts', orderBy: 'name ASC');

    return result.map((map) => Contact.fromMap(map)).toList();
  }

  Future<List<Contact>> getFavoriteContacts() async {
    final db = await database;

    final result = await db.query(
      'contacts',
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'name ASC',
    );

    return result.map((map) => Contact.fromMap(map)).toList();
  }

  Future<int> updateContact(Contact contact) async {
    final db = await database;

    return await db.update(
      'contacts',
      {
        'name': contact.name,
        'phone': contact.phone,
        'email': contact.email,
        'address': contact.address,
        'isFavorite': contact.isFavorite ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [contact.id],
    );
  }

  Future<int> deleteContact(int id) async {
    final db = await database;

    return await db.delete('contacts', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
