import 'package:intl/intl.dart';

class EmailModel {
  final String id;
  final String threadId;
  final String subject;
  final String sender;
  final String senderEmail;
  final String snippet;
  final DateTime date;
  final bool isRead;
  final List<String> labelIds;
  final bool hasAttachments;

  EmailModel({
    required this.id,
    required this.threadId,
    required this.subject,
    required this.sender,
    required this.senderEmail,
    required this.snippet,
    required this.date,
    required this.isRead,
    this.labelIds = const [],
    this.hasAttachments = false,
  });

  factory EmailModel.fromGmailApi(Map<String, dynamic> json) {
    try {
      // Extract headers from the message
      final headers = _extractHeadersFromMessage(json);

      // Get subject
      String subject =
          headers['subject'] ?? headers['Subject'] ?? '(No Subject)';

      // Get from information
      String from = headers['from'] ?? headers['From'] ?? 'Unknown Sender';
      String sender = from;
      String senderEmail = from;

      if (from.contains('<')) {
        final parts = from.split('<');
        sender = parts[0].trim();
        senderEmail = parts[1].replaceAll('>', '').trim();
      } else {
        senderEmail = from;
      }

      // Get date - handle timezone properly
      DateTime date = DateTime.now().toLocal();
      final dateString = headers['date'] ?? headers['Date'];
      if (dateString != null) {
        try {
          date = _parseDate(dateString);
        } catch (e) {
          // Fallback to internalDate
          final internalDate = json['internalDate'];
          if (internalDate != null) {
            // Convert from milliseconds to local time
            date = DateTime.fromMillisecondsSinceEpoch(
              int.parse(internalDate),
            ).toLocal();
          }
        }
      } else {
        final internalDate = json['internalDate'];
        if (internalDate != null) {
          date = DateTime.fromMillisecondsSinceEpoch(
            int.parse(internalDate),
          ).toLocal();
        }
      }

      // Check if read
      final labelIds = List<String>.from(json['labelIds'] ?? []);
      final isRead = !labelIds.contains('UNREAD');

      final threadId = json['threadId']?.toString() ?? '';
      final hasAttachments = _detectAttachments(json['payload']);

      return EmailModel(
        id: json['id'] ?? '',
        threadId: threadId,
        subject: subject,
        sender: sender,
        senderEmail: senderEmail,
        snippet: json['snippet'] ?? '',
        date: date,
        isRead: isRead,
        labelIds: labelIds,
        hasAttachments: hasAttachments,
      );
    } catch (e) {
      print('Error creating EmailModel: $e');
      // Return a basic email model as fallback
      return EmailModel(
        id: json['id'] ?? 'unknown',
        threadId: json['threadId']?.toString() ?? '',
        subject: 'Failed to load subject',
        sender: 'Unknown Sender',
        senderEmail: '',
        snippet: json['snippet'] ?? 'Failed to load email content',
        date: DateTime.now().toLocal(),
        isRead: true,
        labelIds: const [],
        hasAttachments: false,
      );
    }
  }

  static DateTime _parseDate(String dateString) {
    try {
      // Remove timezone abbreviations and extra spaces
      String cleanedDate = dateString
          .replaceAll(
            RegExp(r'\([^)]*\)'),
            '',
          ) // Remove timezone in parentheses
          .replaceAll(' GMT', '') // Remove GMT
          .replaceAll(' UTC', '') // Remove UTC
          .trim();

      // Parse as UTC first, then convert to local time
      final utcDate = DateFormat(
        "EEE, d MMM yyyy HH:mm:ss Z",
      ).parse(cleanedDate, true);

      // Convert to local time
      return utcDate.toLocal();
    } catch (e) {
      print('Failed to parse date with RFC format: $dateString, error: $e');

      // Try alternative formats
      try {
        // Try parsing as ISO format
        return DateTime.parse(dateString).toLocal();
      } catch (e2) {
        print('Failed to parse date with ISO format: $e2');
        // Fallback to current local time
        return DateTime.now().toLocal();
      }
    }
  }

  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays == 0) {
      // Show time in local timezone
      return DateFormat('HH:mm').format(date);
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return DateFormat('dd/MM/yyyy').format(date);
    }
  }

  String get dateFormatted => formattedDate;

  String get fullFormattedDate {
    return DateFormat('EEE, MMM d, yyyy - HH:mm').format(date);
  }

  bool get isStarred => labelIds.contains('STARRED');
  bool get isImportant => labelIds.contains('IMPORTANT');
  bool get inInbox => labelIds.contains('INBOX');
  bool get inSpam => labelIds.contains('SPAM');
  bool get inTrash => labelIds.contains('TRASH');
  bool get isArchived => !inInbox && !inTrash && !inSpam;
  bool get isDraft => labelIds.contains('DRAFT');

  // Rest of the class remains the same...
  static Map<String, String> _extractHeadersFromMessage(
    Map<String, dynamic> json,
  ) {
    final headers = <String, String>{};

    try {
      final payload = json['payload'];
      if (payload != null) {
        _extractHeadersFromPayload(payload, headers);
      }
    } catch (e) {
      print('Error extracting headers from message: $e');
    }

    return headers;
  }

  static void _extractHeadersFromPayload(
    dynamic payload,
    Map<String, String> headers,
  ) {
    try {
      if (payload is Map<String, dynamic>) {
        if (payload['headers'] != null && payload['headers'] is List) {
          final headersList = payload['headers'] as List;
          for (var header in headersList) {
            if (header is Map<String, dynamic>) {
              final name = (header['name'] ?? '').toString().toLowerCase();
              final value = (header['value'] ?? '').toString();
              if (name.isNotEmpty) {
                headers[name] = value;
              }
            }
          }
        }

        if (payload['parts'] != null && payload['parts'] is List) {
          final parts = payload['parts'] as List;
          for (var part in parts) {
            _extractHeadersFromPayload(part, headers);
          }
        }
      }
    } catch (e) {
      print('Error in _extractHeadersFromPayload: $e');
    }
  }

  static bool _detectAttachments(dynamic payload) {
    try {
      if (payload == null) return false;
      if (payload is Map<String, dynamic>) {
        if ((payload['filename'] ?? '').toString().isNotEmpty) return true;
        final parts = payload['parts'];
        if (parts is List) {
          for (final part in parts) {
            if (_detectAttachments(part)) return true;
          }
        }
      }
    } catch (e) {
      print('Error detecting attachments: $e');
    }
    return false;
  }

  @override
  String toString() {
    return 'EmailModel{id: $id, threadId: $threadId, subject: $subject, sender: $sender, date: $date, labels: $labelIds}';
  }
}
