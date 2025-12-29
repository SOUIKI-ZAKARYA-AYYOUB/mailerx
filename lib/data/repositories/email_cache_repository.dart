import 'package:sqflite/sqflite.dart';

import '../databases/app_database.dart';
import '../models/email_model.dart';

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
      batch.insert(_table, {
        'id': email.id,
        'accountEmail': accountEmail,
        'threadId': email.threadId,
        'sender': email.sender,
        'senderEmail': email.senderEmail,
        'subject': email.subject,
        'snippet': email.snippet,
        'date': email.date.toIso8601String(),
        'unread': email.isRead ? 0 : 1,
        'labels': email.labelIds.join(','),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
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

  Future<void> updateLabels({
    required String accountEmail,
    required String emailId,
    required List<String> labels,
    bool? unread,
  }) async {
    if (accountEmail.isEmpty) return;
    final db = await _appDatabase.database;
    await db.update(
      _table,
      {
        'labels': labels.join(','),
        if (unread != null) 'unread': unread ? 1 : 0,
      },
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

  // Draft helpers
  Future<int> upsertDraft({
    required String accountEmail,
    int? id,
    required String toEmail,
    String? cc,
    String? bcc,
    required String subject,
    required String body,
    required String attachmentsJson,
  }) async {
    if (accountEmail.isEmpty) return -1;
    final db = await _appDatabase.database;
    final data = {
      'accountEmail': accountEmail,
      'toEmail': toEmail,
      'cc': cc,
      'bcc': bcc,
      'subject': subject,
      'body': body,
      'attachments': attachmentsJson,
      'updatedAt': DateTime.now().toIso8601String(),
    };
    if (id != null) {
      await db.update(
        'drafts',
        data,
        where: 'id = ?',
        whereArgs: [id],
      );
      return id;
    }
    return await db.insert('drafts', data);
  }

  Future<List<Map<String, dynamic>>> getDrafts(String accountEmail) async {
    if (accountEmail.isEmpty) return [];
    final db = await _appDatabase.database;
    return db.query(
      'drafts',
      where: 'accountEmail = ?',
      whereArgs: [accountEmail],
      orderBy: 'updatedAt DESC',
    );
  }

  Future<void> deleteDraft(int draftId) async {
    final db = await _appDatabase.database;
    await db.delete('drafts', where: 'id = ?', whereArgs: [draftId]);
  }
}
