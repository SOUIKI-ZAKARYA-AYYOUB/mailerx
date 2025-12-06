import 'package:flutter/material.dart';

import 'data/databases/app_database.dart';
import 'data/repositories/email_cache_repository.dart';
import 'data/models/email_model.dart';
import 'service_locator.dart';
import 'logic/services/ai_service.dart';
import 'logic/services/email_service.dart';

class EmailProvider with ChangeNotifier {
  EmailProvider({EmailCacheRepository? cacheRepository})
    : _cacheRepository =
          cacheRepository ?? EmailCacheRepository(sl<AppDatabase>());

  final EmailCacheRepository _cacheRepository;

  List<Map<String, dynamic>> _emails = [];
  bool _isLoading = false;
  bool _isFetchingMore = false;
  String? _error;
  String? _accountEmail;
  String? _nextPageToken;
  bool _hasMore = true;

  List<Map<String, dynamic>> get emails => _emails;
  bool get isLoading => _isLoading;
  bool get isFetchingMore => _isFetchingMore;
  bool get hasMore => _hasMore;
  String? get error => _error;

  Future<void> setAccount(String accountEmail) async {
    if (accountEmail.isEmpty) return;
    if (accountEmail == _accountEmail) {
      await _loadCachedEmails();
      return;
    }
    _error = null;
    _accountEmail = accountEmail;
    _nextPageToken = null;
    _hasMore = true;
    _emails = [];
    await _loadCachedEmails();
  }

  Future<void> _loadCachedEmails() async {
    if (_accountEmail == null) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final cached = await _cacheRepository.getEmails(
        _accountEmail!,
        limit: 200,
      );
      _emails = cached.map(_mapFromCacheRow).toList();
    } catch (e) {
      _error = 'Failed to load cached emails: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshEmails({String? accessToken}) async {
    if (_accountEmail == null) return;
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      if (accessToken == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      final emailService = EmailService(accessToken);
      final result = await emailService.getEmails(maxResults: 20);
      final mapped = result.emails.map(_mapFromEmail).toList();

      _nextPageToken = result.nextPageToken;
      _hasMore = _nextPageToken != null;

      _emails = _mergeEmails(mapped, _emails);
      await _cacheRepository.upsertEmails(_accountEmail!, result.emails);
    } catch (error) {
      _error = 'Failed to fetch emails: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMore({String? accessToken}) async {
    if (_accountEmail == null || _isFetchingMore) {
      return;
    }
    try {
      _isFetchingMore = true;
      _error = null;
      notifyListeners();

      if (accessToken == null) {
        _isFetchingMore = false;
        notifyListeners();
        return;
      }

      // If we don't yet have a page token (e.g., after app relaunch from cache),
      // refresh the first page to obtain one before attempting pagination.
      if (_nextPageToken == null) {
        await refreshEmails(accessToken: accessToken);
        _isFetchingMore = false;
        notifyListeners();
        return;
      }

      final emailService = EmailService(accessToken);
      final result = await emailService.getEmails(
        maxResults: 20,
        pageToken: _nextPageToken,
      );

      _nextPageToken = result.nextPageToken;
      _hasMore = _nextPageToken != null;

      final mapped = result.emails.map(_mapFromEmail).toList();
      _emails = _mergeEmails(_emails, mapped);
      await _cacheRepository.upsertEmails(_accountEmail!, result.emails);
    } catch (error) {
      _error = 'Failed to load more emails: $error';
    } finally {
      _isFetchingMore = false;
      notifyListeners();
    }
  }

  Map<String, dynamic> _mapFromEmail(EmailModel email) {
    return {
      'id': email.id,
      'from': email.sender,
      'senderEmail': email.senderEmail,
      'subject': email.subject,
      'snippet': email.snippet,
      'date': email.dateFormatted,
      'timestamp': email.date,
      'unread': !email.isRead,
    };
  }

  Map<String, dynamic> _mapFromCacheRow(Map<String, dynamic> row) {
    final timestamp = DateTime.tryParse(row['date'] as String? ?? '');
    final email = EmailModel(
      id: row['id'] as String? ?? '',
      subject: row['subject'] as String? ?? '',
      sender: row['sender'] as String? ?? '',
      senderEmail: row['senderEmail'] as String? ?? '',
      snippet: row['snippet'] as String? ?? '',
      date: timestamp ?? DateTime.now(),
      isRead: (row['unread'] as int? ?? 0) == 0,
    );
    return _mapFromEmail(email);
  }

  List<Map<String, dynamic>> _mergeEmails(
    List<Map<String, dynamic>> primary,
    List<Map<String, dynamic>> secondary,
  ) {
    final seen = <String>{};
    final merged = <Map<String, dynamic>>[];

    void addEmails(List<Map<String, dynamic>> source) {
      for (final email in source) {
        final id = (email['id'] ?? '').toString();
        if (id.isEmpty || seen.contains(id)) continue;
        seen.add(id);
        merged.add(email);
      }
    }

    addEmails(primary);
    addEmails(secondary);

    merged.sort((a, b) {
      final aTime = a['timestamp'] as DateTime?;
      final bTime = b['timestamp'] as DateTime?;
      if (aTime == null || bTime == null) return 0;
      return bTime.compareTo(aTime);
    });

    return merged;
  }

  Future<String?> loadEmailBody(String emailId, {String? accessToken}) async {
    try {
      if (accessToken == null) return null;

      final emailService = EmailService(accessToken);
      final body = await emailService.getEmailBody(emailId);
      return body;
    } catch (error) {
      _error = 'Failed to load email body: $error';
      return null;
    }
  }

  Future<String> summarizeEmail(
    String subject,
    String body, {
    String? apiToken,
  }) async {
    try {
      final aiService = AIService();
      return await aiService.summarizeEmail(body);
    } catch (error) {
      throw Exception('Failed to summarize email: $error');
    }
  }

  Future<String> translateEmail(
    String text,
    String targetLanguage, {
    String? apiToken,
  }) async {
    try {
      final aiService = AIService();
      return await aiService.translateText(text, targetLanguage);
    } catch (error) {
      throw Exception('Failed to translate email: $error');
    }
  }

  Future<String> generateReply(
    String subject,
    String emailBody, {
    String? apiToken,
  }) async {
    try {
      final aiService = AIService();
      return await aiService.generateReply(subject, emailBody);
    } catch (error) {
      throw Exception('Failed to generate reply: $error');
    }
  }

  Future<void> sendReply(
    String emailId,
    String replyText, {
    required String toEmail,
    String? accessToken,
  }) async {
    try {
      if (accessToken == null) {
        throw Exception('Access token required');
      }

      final emailService = EmailService(accessToken);
      await emailService.sendThreadedReply(emailId, replyText, toEmail);
    } catch (error) {
      throw Exception('Failed to send reply: $error');
    }
  }

  Future<void> markAsRead(String emailId, {String? accessToken}) async {
    try {
      if (accessToken == null) return;

      final emailService = EmailService(accessToken);
      await emailService.markAsRead(emailId);

      final index = _emails.indexWhere((e) => e['id'] == emailId);
      if (index != -1) {
        _emails[index]['unread'] = false;
      }
      if (_accountEmail != null) {
        await _cacheRepository.updateReadStatus(
          accountEmail: _accountEmail!,
          emailId: emailId,
          unread: false,
        );
      }
      notifyListeners();
    } catch (error) {
      _error = 'Failed to mark as read: $error';
    }
  }

  Future<void> markAsUnread(String emailId, {String? accessToken}) async {
    try {
      if (accessToken == null) return;

      final emailService = EmailService(accessToken);
      await emailService.markAsUnread(emailId);

      final index = _emails.indexWhere((e) => e['id'] == emailId);
      if (index != -1) {
        _emails[index]['unread'] = true;
      }
      if (_accountEmail != null) {
        await _cacheRepository.updateReadStatus(
          accountEmail: _accountEmail!,
          emailId: emailId,
          unread: true,
        );
      }
      notifyListeners();
    } catch (error) {
      _error = 'Failed to mark as unread: $error';
    }
  }
}
