import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:googleapis/gmail/v1.dart';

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
  List<Label> _labels = [];
  List<Map<String, dynamic>> _drafts = [];
  final Map<String, List<Map<String, dynamic>>> _threadCache = {};

  List<Map<String, dynamic>> get emails => _emails;
  bool get isLoading => _isLoading;
  bool get isFetchingMore => _isFetchingMore;
  bool get hasMore => _hasMore;
  String? get error => _error;
  List<Label> get labels => _labels;
  List<Map<String, dynamic>> get drafts => _drafts;
  List<Map<String, dynamic>> thread(String threadId) =>
      _threadCache[threadId] ?? [];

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
    _labels = [];
    _drafts = [];
    _threadCache.clear();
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
      _drafts = await _cacheRepository.getDrafts(_accountEmail!);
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

  Future<void> loadLabels({String? accessToken}) async {
    if (accessToken == null) return;
    try {
      final emailService = EmailService(accessToken);
      _labels = await emailService.listLabels();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load labels: $e';
    }
  }

  Future<List<Map<String, dynamic>>> loadThread(
    String threadId, {
    String? accessToken,
  }) async {
    if (_threadCache.containsKey(threadId)) {
      return _threadCache[threadId]!;
    }
    if (accessToken == null) return [];
    final emailService = EmailService(accessToken);
    final emails = await emailService.getThreadMessages(threadId);
    final mapped = emails.map(_mapFromEmail).toList();
    _threadCache[threadId] = mapped;
    notifyListeners();
    return mapped;
  }

  Future<void> sendNewEmail({
    required List<String> to,
    List<String> cc = const [],
    List<String> bcc = const [],
    required String subject,
    required String body,
    List<EmailAttachment> attachments = const [],
    String? accessToken,
  }) async {
    if (accessToken == null) {
      throw Exception('Access token required');
    }
    final emailService = EmailService(accessToken);
    await emailService.sendEmail(
      to: to,
      cc: cc,
      bcc: bcc,
      subject: subject,
      body: body,
      attachments: attachments,
    );
    await refreshEmails(accessToken: accessToken);
  }

  Future<void> replyToEmail({
    required String originalMessageId,
    required List<String> to,
    required String subject,
    required String body,
    List<EmailAttachment> attachments = const [],
    String? accessToken,
    bool replyAll = false,
  }) async {
    if (accessToken == null) {
      throw Exception('Access token required');
    }
    final emailService = EmailService(accessToken);
    await emailService.replyToMessage(
      originalMessageId: originalMessageId,
      to: to,
      subject: subject,
      body: body,
      attachments: attachments,
      replyAll: replyAll,
    );
    await refreshEmails(accessToken: accessToken);
  }

  Future<void> forwardEmail({
    required String originalMessageId,
    required List<String> to,
    required String subject,
    required String body,
    List<EmailAttachment> attachments = const [],
    String? accessToken,
  }) async {
    if (accessToken == null) {
      throw Exception('Access token required');
    }
    final emailService = EmailService(accessToken);
    await emailService.forwardMessage(
      originalMessageId: originalMessageId,
      to: to,
      subject: subject,
      body: body,
      attachments: attachments,
    );
    await refreshEmails(accessToken: accessToken);
  }

  Future<int> saveDraft({
    required String toEmail,
    String? cc,
    String? bcc,
    required String subject,
    required String body,
    List<EmailAttachment> attachments = const [],
  }) async {
    if (_accountEmail == null) return -1;
    final jsonAttachments = jsonEncode(
      attachments
          .map(
            (a) => {
              'path': a.path,
              'filename': a.filename,
              'mimeType': a.mimeType,
            },
          )
          .toList(),
    );
    final id = await _cacheRepository.upsertDraft(
      accountEmail: _accountEmail!,
      toEmail: toEmail,
      cc: cc,
      bcc: bcc,
      subject: subject,
      body: body,
      attachmentsJson: jsonAttachments,
    );
    _drafts = await _cacheRepository.getDrafts(_accountEmail!);
    notifyListeners();
    return id;
  }

  Future<List<Map<String, dynamic>>> refreshDrafts() async {
    if (_accountEmail == null) return [];
    _drafts = await _cacheRepository.getDrafts(_accountEmail!);
    notifyListeners();
    return _drafts;
  }

  Future<void> deleteDraft(int draftId) async {
    await _cacheRepository.deleteDraft(draftId);
    if (_accountEmail != null) {
      _drafts = await _cacheRepository.getDrafts(_accountEmail!);
      notifyListeners();
    }
  }

  Future<void> archiveEmails(
    List<String> emailIds, {
    String? accessToken,
  }) async {
    if (accessToken == null || _accountEmail == null) return;
    final service = EmailService(accessToken);
    await service.bulkModify(emailIds, removeLabels: ['INBOX']);
    for (final id in emailIds) {
      final labels = _updateLocalLabelsFor(id, remove: ['INBOX']);
      if (labels != null) {
        await _cacheRepository.updateLabels(
          accountEmail: _accountEmail!,
          emailId: id,
          labels: labels,
        );
      }
    }
    notifyListeners();
  }

  Future<void> moveToTrash(
    List<String> emailIds, {
    String? accessToken,
  }) async {
    if (accessToken == null || _accountEmail == null) return;
    final service = EmailService(accessToken);
    for (final id in emailIds) {
      await service.moveToTrash(id);
      final labels = _updateLocalLabelsFor(
        id,
        add: const ['TRASH'],
        remove: const ['INBOX'],
      );
      _emails.removeWhere((e) => e['id'] == id);
      if (labels != null) {
        await _cacheRepository.updateLabels(
          accountEmail: _accountEmail!,
          emailId: id,
          labels: labels,
        );
      }
    }
    notifyListeners();
  }

  Future<void> markAsSpam(
    List<String> emailIds, {
    String? accessToken,
  }) async {
    if (accessToken == null || _accountEmail == null) return;
    final service = EmailService(accessToken);
    for (final id in emailIds) {
      await service.markSpam(id);
      final labels = _updateLocalLabelsFor(
        id,
        add: const ['SPAM'],
        remove: const ['INBOX'],
      );
      if (labels != null) {
        await _cacheRepository.updateLabels(
          accountEmail: _accountEmail!,
          emailId: id,
          labels: labels,
        );
      }
    }
    notifyListeners();
  }

  Future<void> toggleStar(String emailId, bool starred,
      {String? accessToken}) async {
    if (accessToken == null || _accountEmail == null) return;
    final service = EmailService(accessToken);
    await service.toggleStarred(emailId, starred);
    final labels = _updateLocalLabelsFor(
      emailId,
      add: starred ? const ['STARRED'] : null,
      remove: starred ? null : const ['STARRED'],
    );
    if (labels != null) {
      await _cacheRepository.updateLabels(
        accountEmail: _accountEmail!,
        emailId: emailId,
        labels: labels,
      );
    }
    notifyListeners();
  }

  Future<void> toggleImportant(
    String emailId,
    bool important, {
    String? accessToken,
  }) async {
    if (accessToken == null || _accountEmail == null) return;
    final service = EmailService(accessToken);
    await service.toggleImportant(emailId, important);
    final labels = _updateLocalLabelsFor(
      emailId,
      add: important ? const ['IMPORTANT'] : null,
      remove: important ? null : const ['IMPORTANT'],
    );
    if (labels != null) {
      await _cacheRepository.updateLabels(
        accountEmail: _accountEmail!,
        emailId: emailId,
        labels: labels,
      );
    }
    notifyListeners();
  }

  Future<void> applyLabels(
    List<String> emailIds,
    List<String> labelIds, {
    String? accessToken,
  }) async {
    if (accessToken == null || _accountEmail == null) return;
    final service = EmailService(accessToken);
    await service.bulkModify(emailIds, addLabels: labelIds);
    for (final id in emailIds) {
      final updated = _updateLocalLabelsFor(id, add: labelIds);
      if (updated != null) {
        await _cacheRepository.updateLabels(
          accountEmail: _accountEmail!,
          emailId: id,
          labels: updated,
        );
      }
    }
    notifyListeners();
  }

  Future<void> removeLabels(
    List<String> emailIds,
    List<String> labelIds, {
    String? accessToken,
  }) async {
    if (accessToken == null || _accountEmail == null) return;
    final service = EmailService(accessToken);
    await service.bulkModify(emailIds, removeLabels: labelIds);
    for (final id in emailIds) {
      final updated = _updateLocalLabelsFor(id, remove: labelIds);
      if (updated != null) {
        await _cacheRepository.updateLabels(
          accountEmail: _accountEmail!,
          emailId: id,
          labels: updated,
        );
      }
    }
    notifyListeners();
  }

  List<String>? _updateLocalLabelsFor(
    String emailId, {
    List<String>? add,
    List<String>? remove,
    bool? unread,
  }) {
    final index = _emails.indexWhere((e) => e['id'] == emailId);
    if (index == -1) return null;
    final labels = List<String>.from(_emails[index]['labels'] ?? []);
    if (add != null) {
      for (final label in add) {
        if (!labels.contains(label)) labels.add(label);
      }
    }
    if (remove != null) {
      labels.removeWhere((element) => remove.contains(element));
    }
    if (unread != null) {
      _emails[index]['unread'] = unread;
      if (unread) {
        if (!labels.contains('UNREAD')) labels.add('UNREAD');
      } else {
        labels.remove('UNREAD');
      }
    }
    _emails[index]['labels'] = labels;
    _emails[index]['starred'] = labels.contains('STARRED');
    _emails[index]['important'] = labels.contains('IMPORTANT');
    return labels;
  }

  Map<String, dynamic> _mapFromEmail(EmailModel email) {
    return {
      'id': email.id,
      'threadId': email.threadId,
      'from': email.sender,
      'senderEmail': email.senderEmail,
      'subject': email.subject,
      'snippet': email.snippet,
      'date': email.dateFormatted,
      'timestamp': email.date,
      'unread': !email.isRead,
      'labels': email.labelIds,
      'starred': email.isStarred,
      'important': email.isImportant,
      'hasAttachments': email.hasAttachments,
    };
  }

  Map<String, dynamic> _mapFromCacheRow(Map<String, dynamic> row) {
    final timestamp = DateTime.tryParse(row['date'] as String? ?? '');
    final email = EmailModel(
      id: row['id'] as String? ?? '',
      threadId: row['threadId'] as String? ?? '',
      subject: row['subject'] as String? ?? '',
      sender: row['sender'] as String? ?? '',
      senderEmail: row['senderEmail'] as String? ?? '',
      snippet: row['snippet'] as String? ?? '',
      date: timestamp ?? DateTime.now(),
      isRead: (row['unread'] as int? ?? 0) == 0,
      labelIds: (row['labels'] as String? ?? '')
          .split(',')
          .where((e) => e.isNotEmpty)
          .toList(),
      hasAttachments: false,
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

      final labels = _updateLocalLabelsFor(
        emailId,
        unread: false,
        remove: const ['UNREAD'],
      );
      if (_accountEmail != null && labels != null) {
        await _cacheRepository.updateReadStatus(
          accountEmail: _accountEmail!,
          emailId: emailId,
          unread: false,
        );
        await _cacheRepository.updateLabels(
          accountEmail: _accountEmail!,
          emailId: emailId,
          labels: labels,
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

      final labels = _updateLocalLabelsFor(
        emailId,
        unread: true,
        add: const ['UNREAD'],
      );
      if (_accountEmail != null && labels != null) {
        await _cacheRepository.updateReadStatus(
          accountEmail: _accountEmail!,
          emailId: emailId,
          unread: true,
        );
        await _cacheRepository.updateLabels(
          accountEmail: _accountEmail!,
          emailId: emailId,
          labels: labels,
        );
      }
      notifyListeners();
    } catch (error) {
      _error = 'Failed to mark as unread: $error';
    }
  }
}
