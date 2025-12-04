import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

class UserDatabase {
  UserDatabase._();

  static final UserDatabase instance = UserDatabase._();
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    await _initDatabase();
    return _database!;
  }

  Future<void> _initDatabase() async {
    // Configure the appropriate database factory depending on the platform.
    String path;
    if (kIsWeb) {
      // Use no-web-worker mode to avoid shared worker issues in dev.
      databaseFactory = databaseFactoryFfiWebNoWebWorker;
      path = 'mailerx_user.db';
    } else if (defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final dbPath = await getDatabasesPath();
      path = join(dbPath, 'mailerx_user.db');
    } else {
      final dbPath = await getDatabasesPath();
      path = join(dbPath, 'mailerx_user.db');
    }

    _database = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE users(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              email TEXT NOT NULL,
              createdAt TEXT NOT NULL,
              plan TEXT NOT NULL,
              aiUsed INTEGER NOT NULL,
              aiLimit INTEGER NOT NULL,
              periodStart TEXT NOT NULL
            )
          ''');
        },
      ),
    );
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
