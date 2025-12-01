import 'package:flutter/material.dart';
import 'package:mailerx/models/email_model.dart';
import 'package:mailerx/services/ai_service.dart';
import 'package:mailerx/services/auth_service.dart';
import 'package:mailerx/services/email_service.dart';
import 'package:mailerx/services/backend_service.dart';

class EmailProvider with ChangeNotifier {
  final List<EmailModel> _emails = [];
  bool _isLoading = false;
  String? _error;
  String? _activeEmailBody;
  EmailService? _emailService;

  EmailProvider({EmailService? emailService}) {
    _emailService = emailService;
  }

  List<EmailModel> get emails => List.unmodifiable(_emails);
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get activeEmailBody => _activeEmailBody;

  Future<void> fetchEmails(AuthService authService) async {
    final user = authService.currentUser;
    if (user == null) {
      _error = 'User not authenticated';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final emailService = EmailService(user.accessToken);
      final loadedEmails = await emailService.getEmails(
        maxResults: 50,
        batchSize: 15,
      );
      _emails
        ..clear()
        ..addAll(loadedEmails);
    } catch (e) {
      _error = 'Failed to fetch emails: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadEmailBody(String messageId, AuthService authService) async {
    final user = authService.currentUser;
    if (user == null) {
      _error = 'User not authenticated';
      notifyListeners();
      return;
    }

    try {
      final emailService = EmailService(user.accessToken);
      _activeEmailBody = await emailService.getEmailBody(messageId);
    } catch (e) {
      _error = 'Failed to load email content: $e';
      _activeEmailBody = null;
    }
    notifyListeners();
  }

  Future<void> markAsRead(String messageId, AuthService authService) async {
    final user = authService.currentUser;
    if (user == null) return;
    final emailService = EmailService(user.accessToken);
    await emailService.markAsRead(messageId);
    _updateReadState(messageId, true);
  }

  Future<void> markAsUnread(String messageId, AuthService authService) async {
    final user = authService.currentUser;
    if (user == null) return;
    final emailService = EmailService(user.accessToken);
    await emailService.markAsUnread(messageId);
    _updateReadState(messageId, false);
  }

  Future<void> _ensureUsage(AuthService authService) async {
    try {
      final token = await authService.ensureBackendToken();
      await BackendService.instance.consumeAIUsage(token);
    } catch (e) {
      final message = e.toString();
      // Enforce hard stops only for auth/limit errors. Otherwise, allow AI to run
      // so the app still works when the backend is offline.
      if (message.contains('limit_exceeded') ||
          message.contains('User not authenticated')) {
        rethrow;
      }
      debugPrint('Skipping backend usage check: $e');
    }
  }

  Future<String> summarizeEmail(String content, AuthService authService) async {
    await _ensureUsage(authService);
    return AIService().summarizeEmail(content);
  }

  Future<String> translateEmail(
    String content,
    String language,
    AuthService authService,
  ) async {
    await _ensureUsage(authService);
    return AIService().translateText(content, language);
  }

  Future<String> generateReply(
    String content,
    String sender,
    AuthService authService,
  ) async {
    await _ensureUsage(authService);
    return AIService().generateReply(content, sender);
  }

  Future<void> sendReply(
    String originalMessageId,
    String replyContent,
    String toEmail,
    AuthService authService,
  ) async {
    final user = authService.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }
    final emailService = EmailService(user.accessToken);
    await emailService.sendThreadedReply(
      originalMessageId,
      replyContent,
      toEmail,
    );
  }

  void _updateReadState(String messageId, bool isRead) {
    final index = _emails.indexWhere((email) => email.id == messageId);
    if (index != -1) {
      final existing = _emails[index];
      _emails[index] = EmailModel(
        id: existing.id,
        subject: existing.subject,
        sender: existing.sender,
        senderEmail: existing.senderEmail,
        snippet: existing.snippet,
        date: existing.date,
        isRead: isRead,
      );
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void clearActiveBody() {
    _activeEmailBody = null;
    notifyListeners();
  }
}
