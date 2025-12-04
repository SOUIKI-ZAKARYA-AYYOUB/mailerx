import 'package:sqflite/sqflite.dart';

import '../databases/user_database.dart';
import '../models/local_user.dart';

class AiLimitReachedException implements Exception {
  final String message;
  AiLimitReachedException(this.message);

  @override
  String toString() => message;
}

class UserRepository {
  UserRepository(this._database);

  final UserDatabase _database;

  Future<LocalUser?> getUser() async {
    final db = await _database.database;
    final result = await db.query('users', limit: 1);
    if (result.isEmpty) return null;

    final user = LocalUser.fromMap(result.first);
    return _refreshBillingPeriod(user);
  }

  Future<LocalUser> getOrCreateUser({
    required String name,
    required String email,
  }) async {
    final existing = await getUser();
    if (existing != null) return existing;

    final db = await _database.database;
    final now = DateTime.now();
    final newUser = LocalUser(
      name: name,
      email: email,
      createdAt: now,
      plan: 'free',
      aiUsed: 0,
      aiLimit: 20,
      periodStart: now,
    );

    final id = await db.insert('users', newUser.toMap());
    return newUser.copyWith(id: id);
  }

  Future<LocalUser> updateUser(LocalUser user) async {
    final db = await _database.database;
    final id = user.id ?? 1;
    await db.update(
      'users',
      user.copyWith(id: id).toMap(),
      where: 'id = ?',
      whereArgs: [id],
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    final updated = await db.query('users', where: 'id = ?', whereArgs: [id]);
    return LocalUser.fromMap(updated.first);
  }

  Future<LocalUser> incrementAiUsage() async {
    final current = await getUser();
    if (current == null) {
      throw Exception('User not found. Initialize the user first.');
    }

    if (current.aiUsed >= current.aiLimit) {
      throw AiLimitReachedException(
        'AI limit reached for the current billing period.',
      );
    }

    final updated = current.copyWith(aiUsed: current.aiUsed + 1);
    return updateUser(updated);
  }

  Future<LocalUser> resetIfNeeded() async {
    final current = await getUser();
    if (current == null) {
      throw Exception('User not found. Initialize the user first.');
    }
    return _refreshBillingPeriod(current);
  }

  Future<LocalUser> upgradePlan({
    required String plan,
    required int aiLimit,
  }) async {
    final current = await getUser();
    if (current == null) {
      throw Exception('User not found. Initialize the user first.');
    }

    final upgraded = current.copyWith(
      plan: plan,
      aiLimit: aiLimit,
      aiUsed: 0,
      periodStart: DateTime.now(),
    );
    return updateUser(upgraded);
  }

  Future<void> deleteUser() async {
    final db = await _database.database;
    await db.delete('users');
  }

  Future<LocalUser> _refreshBillingPeriod(LocalUser user) async {
    final now = DateTime.now();
    final days = now.difference(user.periodStart).inDays;
    if (days >= 30) {
      final resetUser = user.copyWith(
        aiUsed: 0,
        periodStart: now,
      );
      return updateUser(resetUser);
    }
    return user;
  }
}
