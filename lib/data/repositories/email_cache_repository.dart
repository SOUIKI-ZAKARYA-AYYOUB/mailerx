import 'package:sqflite/sqflite.dart';

import '../databases/app_database.dart';
import '../../models/email_model.dart';

class EmailCacheRepository {
  EmailCacheRepository(this._appDatabase);

  final AppDatabase _appDatabase;
  static const _table = 'emails';

  Future<void> upsertEmails(
    String accountEmail,
    List<EmailModel> emails,
  ) async {
    if (accountEmail.isEmpty || emails.isEmpty) return;
    final db = await _appDatabase.database;
    final batch = db.batch();
    for (final email in emails) {
      batch.insert(
        _table,
        {
          'id': email.id,
          'accountEmail': accountEmail,
          'sender': email.sender,
          'senderEmail': email.senderEmail,
          'subject': email.subject,
          'snippet': email.snippet,
          'date': email.date.toIso8601String(),
          'unread': email.isRead ? 0 : 1,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Map<String, dynamic>>> getEmails(
    String accountEmail, {
    int? limit,
  }) async {
    if (accountEmail.isEmpty) return [];
    final db = await _appDatabase.database;
    return db.query(
      _table,
      where: 'accountEmail = ?',
      whereArgs: [accountEmail],
      orderBy: 'date DESC',
      limit: limit,
    );
  }

  Future<void> updateReadStatus({
    required String accountEmail,
    required String emailId,
    required bool unread,
  }) async {
    if (accountEmail.isEmpty) return;
    final db = await _appDatabase.database;
    await db.update(
      _table,
      {'unread': unread ? 1 : 0},
      where: 'id = ? AND accountEmail = ?',
      whereArgs: [emailId, accountEmail],
    );
  }

  Future<void> clearForAccount(String accountEmail) async {
    if (accountEmail.isEmpty) return;
    final db = await _appDatabase.database;
    await db.delete(
      _table,
      where: 'accountEmail = ?',
      whereArgs: [accountEmail],
    );
  }
}
