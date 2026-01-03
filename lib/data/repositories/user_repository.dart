import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/local_user.dart';

enum AiTool { translate, reply, summarize }

typedef TokenProvider = Future<String?> Function();

class UserRepository {
  final String _baseUrl;
  final TokenProvider _tokenProvider;
  final http.Client _client;

  UserRepository({
    required String baseUrl,
    required TokenProvider tokenProvider,
    http.Client? client,
  }) : _baseUrl = _normalizeBaseUrl(baseUrl),
       _tokenProvider = tokenProvider,
       _client = client ?? http.Client();

  static String _normalizeBaseUrl(String value) {
    var trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Base URL must not be empty.');
    }
    if (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  Uri _usersUri() => Uri.parse('$_baseUrl/users');

  Uri _userUri(String email) {
    final encodedEmail = Uri.encodeComponent(email);
    return Uri.parse('$_baseUrl/users/$encodedEmail');
  }

  Future<Map<String, String>> _headers() async {
    final token = await _tokenProvider();
    if (token == null || token.isEmpty) {
      throw Exception('Firebase ID token is missing.');
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  Future<LocalUser?> getUserByEmail(String email) async {
    final response = await _client.get(
      _userUri(email),
      headers: await _headers(),
    );

    if (response.statusCode == 404) {
      return null;
    }

    if (response.statusCode != 200) {
      throw Exception('Failed to load user: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final user = LocalUser.fromMap(data);
    return _hydrateUser(user);
  }

  Future<LocalUser> createUser(LocalUser user) async {
    final response = await _client.post(
      _usersUri(),
      headers: await _headers(),
      body: jsonEncode(user.toMap()),
    );

    if (response.statusCode != 201) {
      throw Exception('Failed to create user: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return LocalUser.fromMap(data);
  }

  Future<LocalUser> updateUser(LocalUser user) async {
    final response = await _client.put(
      _userUri(user.email),
      headers: await _headers(),
      body: jsonEncode(user.toMap()),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update user: ${response.body}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return LocalUser.fromMap(data);
  }

  Future<void> deleteUser() async {
    throw UnimplementedError(
      'Deleting users is not supported in the remote repository.',
    );
  }

  Future<LocalUser> _hydrateUser(LocalUser user) async {
    var patched = user;
    bool needsUpdate = false;
    const minLimit = 10;

    if (patched.translationLimit == 0) {
      patched = patched.copyWith(translationLimit: minLimit);
      needsUpdate = true;
    }
    if (patched.replyLimit == 0) {
      patched = patched.copyWith(replyLimit: minLimit);
      needsUpdate = true;
    }
    if (patched.summaryLimit == 0) {
      patched = patched.copyWith(summaryLimit: minLimit);
      needsUpdate = true;
    }

    final desiredTotal =
        patched.translationLimit + patched.replyLimit + patched.summaryLimit;
    if (patched.aiLimit != desiredTotal) {
      patched = patched.copyWith(aiLimit: desiredTotal);
      needsUpdate = true;
    }

    if (needsUpdate) {
      patched = await updateUser(patched);
    }

    return patched;
  }

  Future<LocalUser> ensurePeriod(LocalUser user) async {
    final now = DateTime.now();
    final translationLimit = user.translationLimit == 0
        ? 10
        : user.translationLimit;
    final replyLimit = user.replyLimit == 0 ? 10 : user.replyLimit;
    final summaryLimit = user.summaryLimit == 0 ? 10 : user.summaryLimit;

    var working = user.copyWith(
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
      return await updateUser(resetUser);
    }

    if (working != user) {
      working = await updateUser(working);
    }
    return working;
  }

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
        return await updateUser(updated);
      case AiTool.reply:
        if (refreshed.replyUsed >= refreshed.replyLimit) {
          throw Exception('Reply limit reached for current period');
        }
        final updated = refreshed.copyWith(
          replyUsed: refreshed.replyUsed + 1,
          aiUsed: refreshed.aiUsed + 1,
        );
        return await updateUser(updated);
      case AiTool.summarize:
        if (refreshed.summaryUsed >= refreshed.summaryLimit) {
          throw Exception('Summary limit reached for current period');
        }
        final updated = refreshed.copyWith(
          summaryUsed: refreshed.summaryUsed + 1,
          aiUsed: refreshed.aiUsed + 1,
        );
        return await updateUser(updated);
    }
  }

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
    return await updateUser(updated);
  }
}
