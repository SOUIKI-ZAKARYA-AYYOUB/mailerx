import 'package:flutter/material.dart';
import 'services/email_service.dart';
import 'services/ai_service.dart';

class EmailProvider with ChangeNotifier {
  List<Map<String, dynamic>> _emails = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get emails => _emails;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchEmails({
    String? accessToken,
    bool append = false,
    int maxResults = 50,
  }) async {
    try {
      _isLoading = !append;
      _error = null;
      notifyListeners();

      // If no access token provided, we'll skip fetching
      if (accessToken == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      final emailService = EmailService(accessToken);
      final emailList = await emailService.getEmails(
        maxResults: maxResults,
      );

      // Convert EmailModel to Map<String, dynamic> for compatibility
      final fetched = emailList.map((email) {
        return {
          'id': email.id,
          'from': email.sender,
          'subject': email.subject,
          'snippet': email.snippet,
          'date': email.dateFormatted,
          'unread': !email.isRead,
        };
      }).toList();

      if (append) {
        final existingIds = _emails.map((e) => e['id']).toSet();
        final newOnes =
            fetched.where((e) => !existingIds.contains(e['id'])).toList();
        _emails = [...newOnes, ..._emails];
      } else {
        _emails = fetched;
      }
    } catch (error) {
      _error = 'Failed to fetch emails: $error';
      print('Error fetching emails: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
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
    String? accessToken,
  }) async {
    try {
      if (accessToken == null) {
        throw Exception('Access token required');
      }

      final emailService = EmailService(accessToken);
      // TODO: Get the actual sender email from the email object
      const toEmail = 'recipient@example.com';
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

      // Update local state
      final index = _emails.indexWhere((e) => e['id'] == emailId);
      if (index != -1) {
        _emails[index]['unread'] = false;
        notifyListeners();
      }
    } catch (error) {
      _error = 'Failed to mark as read: $error';
    }
  }

  Future<void> markAsUnread(String emailId, {String? accessToken}) async {
    try {
      if (accessToken == null) return;

      final emailService = EmailService(accessToken);
      await emailService.markAsUnread(emailId);

      // Update local state
      final index = _emails.indexWhere((e) => e['id'] == emailId);
      if (index != -1) {
        _emails[index]['unread'] = true;
        notifyListeners();
      }
    } catch (error) {
      _error = 'Failed to mark as unread: $error';
    }
  }
}
