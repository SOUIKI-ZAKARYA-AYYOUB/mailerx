import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static const _dbName = 'mailerx_local.db';
  static const _dbVersion = 3;

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await _createUsersTable(db);
        await _createEmailsTable(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
              'ALTER TABLE users ADD COLUMN translationUsed INTEGER NOT NULL DEFAULT 0');
          await db.execute(
              'ALTER TABLE users ADD COLUMN translationLimit INTEGER NOT NULL DEFAULT 10');
          await db.execute(
              'ALTER TABLE users ADD COLUMN replyUsed INTEGER NOT NULL DEFAULT 0');
          await db.execute(
              'ALTER TABLE users ADD COLUMN replyLimit INTEGER NOT NULL DEFAULT 10');
          await db.execute(
              'ALTER TABLE users ADD COLUMN summaryUsed INTEGER NOT NULL DEFAULT 0');
          await db.execute(
              'ALTER TABLE users ADD COLUMN summaryLimit INTEGER NOT NULL DEFAULT 10');
        }
        if (oldVersion < 3) {
          await _createEmailsTable(db);
          await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_users_email ON users(email)');
        }
      },
    );
  }

  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        plan TEXT NOT NULL,
        aiUsed INTEGER NOT NULL,
        aiLimit INTEGER NOT NULL,
        translationUsed INTEGER NOT NULL,
        translationLimit INTEGER NOT NULL,
        replyUsed INTEGER NOT NULL,
        replyLimit INTEGER NOT NULL,
        summaryUsed INTEGER NOT NULL,
        summaryLimit INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        periodStart TEXT NOT NULL
      )
    ''');
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_users_email ON users(email)');
  }

  Future<void> _createEmailsTable(Database db) async {
    await db.execute('''
      CREATE TABLE emails(
        id TEXT NOT NULL,
        accountEmail TEXT NOT NULL,
        sender TEXT,
        senderEmail TEXT,
        subject TEXT,
        snippet TEXT,
        date TEXT,
        unread INTEGER NOT NULL,
        PRIMARY KEY(id, accountEmail)
      )
    ''');
    await db.execute(
        'CREATE INDEX IF NOT EXISTS idx_emails_account_date ON emails(accountEmail, date DESC)');
  }
}
