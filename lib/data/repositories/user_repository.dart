import 'package:sqflite/sqflite.dart';
import '../databases/app_database.dart';
import '../models/local_user.dart';

enum AiTool { translate, reply, summarize }

class UserRepository {
  final AppDatabase _appDatabase;
  UserRepository(this._appDatabase);

  static const _table = 'users';

  Future<LocalUser?> _hydrateUser(Map<String, dynamic> data) async {
    var user = LocalUser.fromMap(data);
    bool needsUpdate = false;

    if (user.translationLimit == 0 ||
        user.replyLimit == 0 ||
        user.summaryLimit == 0) {
      user = user.copyWith(
        translationLimit:
            user.translationLimit == 0 ? 10 : user.translationLimit,
        replyLimit: user.replyLimit == 0 ? 10 : user.replyLimit,
        summaryLimit: user.summaryLimit == 0 ? 10 : user.summaryLimit,
      );
      needsUpdate = true;
    }
    final desiredTotal =
        user.translationLimit + user.replyLimit + user.summaryLimit;
    if (user.aiLimit != desiredTotal) {
      user = user.copyWith(aiLimit: desiredTotal);
      needsUpdate = true;
    }
    if (needsUpdate) {
      await updateUser(user);
    }
    return user;
  }

  Future<LocalUser?> getUser() async {
    final db = await _appDatabase.database;
    final res = await db.query(_table, limit: 1);
    if (res.isEmpty) return null;
    return _hydrateUser(res.first);
  }

  Future<LocalUser?> getUserByEmail(String email) async {
    final db = await _appDatabase.database;
    final res = await db.query(
      _table,
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    if (res.isEmpty) return null;
    return _hydrateUser(res.first);
  }

  Future<LocalUser> createUser(LocalUser user) async {
    final db = await _appDatabase.database;
    final id = await db.insert(_table, user.toMap());
    return user.copyWith(id: id);
  }

  Future<void> updateUser(LocalUser user) async {
    if (user.id == null) return;
    final db = await _appDatabase.database;
    await db.update(
      _table,
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<void> deleteUser() async {
    final db = await _appDatabase.database;
    await db.delete(_table);
  }

  /// Resets usage if more than 30 days elapsed since periodStart.
  Future<LocalUser> ensurePeriod(LocalUser user) async {
    final now = DateTime.now();
    final int translationLimit = user.translationLimit == 0 ? 10 : user.translationLimit;
    final int replyLimit = user.replyLimit == 0 ? 10 : user.replyLimit;
    final int summaryLimit = user.summaryLimit == 0 ? 10 : user.summaryLimit;

    LocalUser working = user.copyWith(
      translationLimit: translationLimit,
      replyLimit: replyLimit,
      summaryLimit: summaryLimit,
    );

    final desiredTotal = translationLimit + replyLimit + summaryLimit;

    if (working.aiLimit != desiredTotal) {
      working = working.copyWith(aiLimit: desiredTotal);
    }
    if (now.difference(user.periodStart).inDays >= 30) {
      final resetUser = working.copyWith(
        aiUsed: 0,
        translationUsed: 0,
        replyUsed: 0,
        summaryUsed: 0,
        periodStart: now,
      );
      await updateUser(resetUser);
      return resetUser;
    }
    if (working != user) {
      await updateUser(working);
    }
    return working;
  }

  /// Increment AI usage by tool; throws if at or above limit.
  Future<LocalUser> incrementUsage(LocalUser user, AiTool tool) async {
    final refreshed = await ensurePeriod(user);

    switch (tool) {
      case AiTool.translate:
        if (refreshed.translationUsed >= refreshed.translationLimit) {
          throw Exception('Translation limit reached for current period');
        }
        final updated = refreshed.copyWith(
          translationUsed: refreshed.translationUsed + 1,
          aiUsed: refreshed.aiUsed + 1,
        );
        await updateUser(updated);
        return updated;
      case AiTool.reply:
        if (refreshed.replyUsed >= refreshed.replyLimit) {
          throw Exception('Reply limit reached for current period');
        }
        final updated = refreshed.copyWith(
          replyUsed: refreshed.replyUsed + 1,
          aiUsed: refreshed.aiUsed + 1,
        );
        await updateUser(updated);
        return updated;
      case AiTool.summarize:
        if (refreshed.summaryUsed >= refreshed.summaryLimit) {
          throw Exception('Summary limit reached for current period');
        }
        final updated = refreshed.copyWith(
          summaryUsed: refreshed.summaryUsed + 1,
          aiUsed: refreshed.aiUsed + 1,
        );
        await updateUser(updated);
        return updated;
    }
  }

  /// Upgrade plan; updates limit and plan name.
  Future<LocalUser> upgradePlan({
    required LocalUser user,
    required String planName,
    required int translationLimit,
    required int replyLimit,
    required int summaryLimit,
  }) async {
    final updated = user.copyWith(
      plan: planName,
      translationLimit: translationLimit,
      replyLimit: replyLimit,
      summaryLimit: summaryLimit,
      aiLimit: translationLimit + replyLimit + summaryLimit,
    );
    await updateUser(updated);
    return updated;
  }
}
