import 'dart:convert';
import 'dart:io';
import 'dart:math';
import '../../data/models/email_model.dart';
import 'package:googleapis/gmail/v1.dart';
import 'package:http/http.dart' as http;

class EmailFetchResult {
  final List<EmailModel> emails;
  final String? nextPageToken;

  EmailFetchResult({required this.emails, this.nextPageToken});
}

class EmailAttachment {
  final String path;
  final String filename;
  final String mimeType;

  const EmailAttachment({
    required this.path,
    required this.filename,
    required this.mimeType,
  });
}

class GoogleAuthClient extends http.BaseClient {
  final Map<String, String> _headers;
  final http.Client _client = http.Client();

  GoogleAuthClient(String accessToken)
    : _headers = {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      };

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers.addAll(_headers);
    return _client.send(request);
  }
}

class EmailService {
  final String accessToken;

  EmailService(this.accessToken);

  GmailApi get _gmailApi {
    final client = GoogleAuthClient(accessToken);
    return GmailApi(client);
  }

  Future<EmailFetchResult> getEmails({
    int maxResults = 20,
    int batchSize = 20,
    String? pageToken,
  }) async {
    try {
      print('🔍 Fetching emails...');

      // First, get the list of message IDs - order by internalDate to get latest first
      final messagesResponse = await _gmailApi.users.messages.list(
        'me',
        maxResults: maxResults,
        includeSpamTrash: true,
        pageToken: pageToken,
      );

      final messages = messagesResponse.messages ?? [];
      print('📨 Found ${messages.length} messages');

      if (messages.isEmpty) {
        return EmailFetchResult(
          emails: const [],
          nextPageToken: messagesResponse.nextPageToken,
        );
      }

      final emails = <EmailModel>[];

      // Process messages in batches to avoid rate limiting
      for (int i = 0; i < messages.length; i += batchSize) {
        final batch = messages.sublist(
          i,
          i + batchSize > messages.length ? messages.length : i + batchSize,
        );

        print(
          '🔄 Processing batch ${(i ~/ batchSize) + 1} of ${(messages.length / batchSize).ceil()}',
        );

        // Process each message in the current batch
        for (var message in batch) {
          try {
            if (message.id == null) continue;

            print('📥 Fetching message: ${message.id}');

            // Get basic message info first (faster)
            final basicMessage = await _gmailApi.users.messages.get(
              'me',
              message.id!,
              format: 'metadata',
              metadataHeaders: ['Subject', 'From', 'Date'],
            );

            // Convert the Message object to JSON properly
            final messageJson = _messageToJson(basicMessage);

            final email = EmailModel.fromGmailApi(messageJson);
            emails.add(email);

            print('✅ ${emails.length}/${messages.length}: ${email.subject}');
          } catch (e) {
            print('❌ Error processing message ${message.id}: $e');
            // Add a fallback email entry
            emails.add(
              EmailModel(
                id: message.id ?? 'error',
                threadId: message.threadId ?? '',
                subject: 'Error loading email',
                sender: 'System',
                senderEmail: '',
                snippet: 'Could not load this email',
                date: DateTime.now(),
                isRead: true,
                labelIds: message.labelIds ?? const [],
                hasAttachments: false,
              ),
            );
          }
        }

        // Add delay between batches to avoid rate limiting
        if (i + batchSize < messages.length) {
          print('⏳ Waiting before next batch...');
          await Future.delayed(Duration(seconds: 1));
        }
      }

      print('🎉 Successfully processed ${emails.length} emails');

      // Sort emails by date (newest first) - double check the order
      emails.sort((a, b) => b.date.compareTo(a.date));

      // Log the first few emails to verify order
      if (emails.isNotEmpty) {
        print('📅 Email order verification:');
        for (int i = 0; i < min(3, emails.length); i++) {
          print('${i + 1}. ${emails[i].date} - ${emails[i].subject}');
        }
      }

      return EmailFetchResult(
        emails: emails,
        nextPageToken: messagesResponse.nextPageToken,
      );
    } catch (e) {
      print('💥 Error fetching emails: $e');
      rethrow;
    }
  }

  Future<List<Label>> listLabels() async {
    final response = await _gmailApi.users.labels.list('me');
    return response.labels ?? <Label>[];
  }

  Future<List<EmailModel>> getThreadMessages(String threadId) async {
    final thread = await _gmailApi.users.threads.get(
      'me',
      threadId,
      format: 'metadata',
      metadataHeaders: ['Subject', 'From', 'Date'],
    );
    final messages = thread.messages ?? [];
    final mapped = <EmailModel>[];
    for (final message in messages) {
      mapped.add(EmailModel.fromGmailApi(_messageToJson(message)));
    }
    mapped.sort((a, b) => b.date.compareTo(a.date));
    return mapped;
  }

  Future<void> modifyLabels(
    String messageId, {
    List<String>? addLabels,
    List<String>? removeLabels,
  }) async {
    final request = ModifyMessageRequest(
      addLabelIds: addLabels,
      removeLabelIds: removeLabels,
    );
    await _gmailApi.users.messages.modify(request, 'me', messageId);
  }

  Future<void> bulkModify(
    List<String> messageIds, {
    List<String>? addLabels,
    List<String>? removeLabels,
  }) async {
    for (final id in messageIds) {
      await modifyLabels(id, addLabels: addLabels, removeLabels: removeLabels);
    }
  }

  Future<void> archiveMessage(String messageId) async {
    await modifyLabels(messageId, removeLabels: ['INBOX']);
  }

  Future<void> moveToTrash(String messageId) async {
    await _gmailApi.users.messages.trash('me', messageId);
  }

  Future<void> markSpam(String messageId) async {
    await modifyLabels(
      messageId,
      addLabels: ['SPAM'],
      removeLabels: ['INBOX'],
    );
  }

  Future<void> toggleStarred(String messageId, bool starred) async {
    if (starred) {
      await modifyLabels(messageId, addLabels: ['STARRED']);
    } else {
      await modifyLabels(messageId, removeLabels: ['STARRED']);
    }
  }

  Future<void> toggleImportant(String messageId, bool important) async {
    if (important) {
      await modifyLabels(messageId, addLabels: ['IMPORTANT']);
    } else {
      await modifyLabels(messageId, removeLabels: ['IMPORTANT']);
    }
  }

  // Convert Message object to JSON properly
  Map<String, dynamic> _messageToJson(Message message) {
    final json = <String, dynamic>{
      'id': message.id,
      'threadId': message.threadId,
      'labelIds': message.labelIds,
      'snippet': message.snippet,
      'historyId': message.historyId,
      'internalDate': message.internalDate,
    };

    // Handle payload
    if (message.payload != null) {
      json['payload'] = _messagePartToJson(message.payload!);
    }

    // Handle sizeEstimate
    if (message.sizeEstimate != null) {
      json['sizeEstimate'] = message.sizeEstimate;
    }

    return json;
  }

  // Convert MessagePart object to JSON properly
  Map<String, dynamic> _messagePartToJson(MessagePart part) {
    final json = <String, dynamic>{
      'partId': part.partId,
      'mimeType': part.mimeType,
      'filename': part.filename,
      'headers': part.headers
          ?.map((header) => _messageHeaderToJson(header))
          .toList(),
      'body': part.body != null ? _messageBodyToJson(part.body!) : null,
    };

    // Handle parts recursively
    if (part.parts != null) {
      json['parts'] = part.parts!.map(_messagePartToJson).toList();
    }

    return json;
  }

  // Convert MessageHeader object to JSON
  Map<String, dynamic> _messageHeaderToJson(MessagePartHeader header) {
    return {'name': header.name, 'value': header.value};
  }

  // Convert MessagePartBody object to JSON
  Map<String, dynamic> _messageBodyToJson(MessagePartBody body) {
    return {
      'size': body.size,
      'data': body.data,
      'attachmentId': body.attachmentId,
    };
  }

  Future<Map<String, dynamic>> getEmailDetails(String messageId) async {
    try {
      final message = await _gmailApi.users.messages.get(
        'me',
        messageId,
        format: 'full',
      );

      return _messageToJson(message);
    } catch (e) {
      print('Error fetching email details: $e');
      return {};
    }
  }

  Future<void> sendEmail({
    required List<String> to,
    List<String> cc = const [],
    List<String> bcc = const [],
    required String subject,
    required String body,
    List<EmailAttachment> attachments = const [],
    String? threadId,
    bool isHtml = false,
    Map<String, String>? extraHeaders,
  }) async {
    final raw = await _buildRawEmail(
      to: to,
      cc: cc,
      bcc: bcc,
      subject: subject,
      body: body,
      attachments: attachments,
      isHtml: isHtml,
      extraHeaders: extraHeaders,
    );

    final message = Message()..raw = raw;
    if (threadId != null && threadId.isNotEmpty) {
      message.threadId = threadId;
    }
    await _gmailApi.users.messages.send(message, 'me');
  }

  Future<void> replyToMessage({
    required String originalMessageId,
    required List<String> to,
    required String subject,
    required String body,
    List<EmailAttachment> attachments = const [],
    bool replyAll = false,
  }) async {
    final original = await _gmailApi.users.messages.get(
      'me',
      originalMessageId,
    );
    final headers = original.payload?.headers;
    final messageIdHeader = _headerValue(headers, 'Message-ID');
    final referencesHeader = _headerValue(headers, 'References');

    final recipients = replyAll
        ? _collectReplyAllRecipients(original, to)
        : to;

    final raw = await _buildRawEmail(
      to: recipients,
      subject: subject.startsWith('Re:') ? subject : 'Re: $subject',
      body: body,
      attachments: attachments,
      extraHeaders: {
        if (messageIdHeader != null) 'In-Reply-To': messageIdHeader,
        if (referencesHeader != null) 'References': referencesHeader,
      },
    );

    final message = Message()
      ..raw = raw
      ..threadId = original.threadId;

    await _gmailApi.users.messages.send(message, 'me');
  }

  Future<void> forwardMessage({
    required String originalMessageId,
    required List<String> to,
    required String subject,
    required String body,
    List<EmailAttachment> attachments = const [],
  }) async {
    final original = await _gmailApi.users.messages.get(
      'me',
      originalMessageId,
      format: 'full',
    );
    final originalBody = _extractReadableContent(original);
    final forwardBody = '$body\n\n---------- Forwarded message ----------\n$originalBody';

    final raw = await _buildRawEmail(
      to: to,
      subject: subject.startsWith('Fwd:') ? subject : 'Fwd: $subject',
      body: forwardBody,
      attachments: attachments,
    );

    final message = Message()..raw = raw;
    await _gmailApi.users.messages.send(message, 'me');
  }

  Future<void> markAsRead(String messageId) async {
    try {
      print('📖 Marking email $messageId as read');

      final modifyRequest = ModifyMessageRequest(removeLabelIds: ['UNREAD']);

      await _gmailApi.users.messages.modify(modifyRequest, 'me', messageId);

      print('✅ Email marked as read successfully');
    } catch (e) {
      print('❌ Error marking email as read: $e');
      throw Exception('Failed to mark email as read: $e');
    }
  }

  Future<void> markAsUnread(String messageId) async {
    try {
      print('📖 Marking email $messageId as unread');

      final modifyRequest = ModifyMessageRequest(addLabelIds: ['UNREAD']);

      await _gmailApi.users.messages.modify(modifyRequest, 'me', messageId);

      print('✅ Email marked as unread successfully');
    } catch (e) {
      print('❌ Error marking email as unread: $e');
      throw Exception('Failed to mark email as unread: $e');
    }
  }

  Future<String> getEmailBody(String messageId) async {
    try {
      final message = await _gmailApi.users.messages.get(
        'me',
        messageId,
        format: 'full',
      );

      final body = _extractReadableContent(message);
      return body.isNotEmpty ? body : 'No readable content found.';
    } catch (e) {
      print('Error fetching email body: $e');
      return 'Failed to load email content. Error: $e';
    }
  }

  String _extractReadableContent(Message message) {
    try {
      if (message.payload == null) {
        return message.snippet ?? 'No content available.';
      }

      String content = '';

      // First, try to extract plain text
      content = _extractPlainText(message.payload!);

      // If no plain text found, try to extract HTML and convert to readable text
      if (content.isEmpty) {
        content = _extractAndCleanHtml(message.payload!);
      }

      // If still no content, use snippet
      if (content.isEmpty) {
        content = message.snippet ?? 'No readable content available.';
      }

      return _cleanContent(content);
    } catch (e) {
      print('Error extracting readable content: $e');
      return message.snippet ?? 'Error loading content.';
    }
  }

  String _extractPlainText(MessagePart part) {
    String text = '';

    try {
      // Check if this part is plain text
      if (part.mimeType == 'text/plain' && part.body?.data != null) {
        final decoded = _decodeBase64(part.body!.data!);
        if (decoded.isNotEmpty) {
          text += decoded + '\n\n';
        }
      }

      // Check if this part is multipart and contains plain text
      if (part.mimeType == 'multipart/alternative' ||
          part.mimeType == 'multipart/mixed' ||
          part.parts != null) {
        // Look for plain text parts first
        for (var subPart in part.parts ?? []) {
          if (subPart.mimeType == 'text/plain' && subPart.body?.data != null) {
            final decoded = _decodeBase64(subPart.body!.data!);
            if (decoded.isNotEmpty) {
              text += decoded + '\n\n';
              break; // Prefer plain text
            }
          }
        }

        // If no plain text found, check other parts
        if (text.isEmpty) {
          for (var subPart in part.parts ?? []) {
            text += _extractPlainText(subPart);
          }
        }
      }
    } catch (e) {
      print('Error in _extractPlainText: $e');
    }

    return text;
  }

  String _extractAndCleanHtml(MessagePart part) {
    String htmlContent = '';

    try {
      // Extract HTML content
      if (part.mimeType == 'text/html' && part.body?.data != null) {
        final decoded = _decodeBase64(part.body!.data!);
        if (decoded.isNotEmpty) {
          htmlContent += decoded;
        }
      }

      // Check multipart for HTML
      if (part.parts != null) {
        for (var subPart in part.parts!) {
          htmlContent += _extractAndCleanHtml(subPart);
        }
      }

      // Clean HTML and convert to readable text
      if (htmlContent.isNotEmpty) {
        return _htmlToReadableText(htmlContent);
      }
    } catch (e) {
      print('Error in _extractAndCleanHtml: $e');
    }

    return htmlContent;
  }

  String _htmlToReadableText(String html) {
    try {
      // Remove HTML tags but preserve line breaks and basic structure
      String text = html
          .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
          .replaceAll(RegExp(r'<p\b[^>]*>', caseSensitive: false), '\n')
          .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n')
          .replaceAll(RegExp(r'<div\b[^>]*>', caseSensitive: false), '\n')
          .replaceAll(RegExp(r'</div>', caseSensitive: false), '\n')
          .replaceAll(RegExp(r'<[^>]*>'), '') // Remove all other tags
          .replaceAll(RegExp(r'&nbsp;'), ' ')
          .replaceAll(RegExp(r'&amp;'), '&')
          .replaceAll(RegExp(r'&lt;'), '<')
          .replaceAll(RegExp(r'&gt;'), '>')
          .replaceAll(RegExp(r'&quot;'), '"')
          .replaceAll(RegExp(r'&#39;'), "'");

      // Clean up multiple newlines and spaces
      text = text
          .replaceAll(
            RegExp(r'\n\s*\n\s*\n'),
            '\n\n',
          ) // Multiple newlines to double
          .replaceAll(RegExp(r'[ \t]+'), ' ') // Multiple spaces to single
          .replaceAll(
            RegExp(r'^\s+', multiLine: true),
            '',
          ) // Trim start of lines
          .replaceAll(RegExp(r'\s+$', multiLine: true), '') // Trim end of lines
          .trim();

      return text;
    } catch (e) {
      print('Error converting HTML to text: $e');
      return html; // Return original if conversion fails
    }
  }

  String _cleanContent(String content) {
    try {
      return content
          .replaceAll(
            RegExp(r'\n\s*\n\s*\n'),
            '\n\n',
          ) // Multiple newlines to double
          .replaceAll(RegExp(r'[ \t]+'), ' ') // Multiple spaces to single
          .replaceAll(
            RegExp(r'^\s+', multiLine: true),
            '',
          ) // Trim start of lines
          .replaceAll(RegExp(r'\s+$', multiLine: true), '') // Trim end of lines
          .trim();
    } catch (e) {
      print('Error cleaning content: $e');
      return content;
    }
  }

  Future<String> _buildRawEmail({
    required List<String> to,
    List<String> cc = const [],
    List<String> bcc = const [],
    required String subject,
    required String body,
    List<EmailAttachment> attachments = const [],
    bool isHtml = false,
    Map<String, String>? extraHeaders,
  }) async {
    final boundary =
        'mailerx-${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(1 << 32)}';
    final buffer = StringBuffer();

    buffer.writeln('Content-Type: multipart/mixed; boundary=\"$boundary\"');
    buffer.writeln('MIME-Version: 1.0');
    buffer.writeln('Subject: $subject');
    buffer.writeln('To: ${_formatAddresses(to)}');
    if (cc.isNotEmpty) buffer.writeln('Cc: ${_formatAddresses(cc)}');
    if (bcc.isNotEmpty) buffer.writeln('Bcc: ${_formatAddresses(bcc)}');
    extraHeaders?.forEach((key, value) => buffer.writeln('$key: $value'));
    buffer.writeln();

    // Body part
    buffer.writeln('--$boundary');
    buffer.writeln(
      'Content-Type: ${isHtml ? 'text/html' : 'text/plain'}; charset=\"utf-8\"',
    );
    buffer.writeln('Content-Transfer-Encoding: 7bit');
    buffer.writeln();
    buffer.writeln(body);
    buffer.writeln();

    // Attachments
    for (final attachment in attachments) {
      final file = File(attachment.path);
      if (!await file.exists()) continue;
      final bytes = await file.readAsBytes();
      final encoded = base64Encode(bytes);
      final mimeType = attachment.mimeType.isNotEmpty
          ? attachment.mimeType
          : 'application/octet-stream';
      buffer.writeln('--$boundary');
      buffer.writeln('Content-Type: $mimeType; name=\"${attachment.filename}\"');
      buffer.writeln(
        'Content-Disposition: attachment; filename=\"${attachment.filename}\"',
      );
      buffer.writeln('Content-Transfer-Encoding: base64');
      buffer.writeln();
      buffer.writeln(encoded);
      buffer.writeln();
    }

    buffer.writeln('--$boundary--');

    return base64Url.encode(utf8.encode(buffer.toString()));
  }

  String _formatAddresses(List<String> addresses) {
    return addresses.map((a) => a.trim()).where((a) => a.isNotEmpty).join(', ');
  }

  String? _headerValue(List<MessagePartHeader>? headers, String key) {
    if (headers == null) return null;
    for (final header in headers) {
      if ((header.name ?? '').toLowerCase() == key.toLowerCase()) {
        return header.value;
      }
    }
    return null;
  }

  List<String> _collectReplyAllRecipients(
    Message original,
    List<String> currentTo,
  ) {
    final headers = original.payload?.headers ?? [];
    final recipients = <String>{...currentTo.map((e) => e.trim())};
    final toHeader = _headerValue(headers, 'To');
    final ccHeader = _headerValue(headers, 'Cc');

    void addHeader(String? value) {
      if (value == null) return;
      value.split(',').map((e) => e.trim()).forEach((addr) {
        if (addr.isNotEmpty) recipients.add(addr);
      });
    }

    addHeader(toHeader);
    addHeader(ccHeader);
    return recipients.toList();
  }

  String _decodeBase64(String data) {
    try {
      if (data.isEmpty) return '';

      // Clean the base64 string - replace URL-safe characters
      String cleaned = data
          .replaceAll('-', '+')
          .replaceAll('_', '/')
          .replaceAll(RegExp(r'\s'), ''); // Remove whitespace

      // Add padding if needed
      switch (cleaned.length % 4) {
        case 2:
          cleaned += '==';
          break;
        case 3:
          cleaned += '=';
          break;
      }

      try {
        final decoded = utf8.decode(base64.decode(cleaned));
        return decoded;
      } catch (e) {
        print('Base64 decode failed, trying base64Url: $e');
        // Try base64Url as fallback
        try {
          final decoded = utf8.decode(base64Url.decode(cleaned));
          return decoded;
        } catch (e2) {
          print('Base64Url decode also failed: $e2');
          return '[Unable to decode content]';
        }
      }
    } catch (e) {
      print('Error in _decodeBase64: $e');
      return '[Unable to decode content]';
    }
  }

  // SEND REPLY METHODS - NOW INSIDE THE CLASS

  Future<void> sendReply(
    String originalMessageId,
    String replyContent,
    String toEmail,
  ) async {
    try {
      print('📤 Sending reply to: $toEmail');

      // Create the email message
      final message = _createReplyMessage(
        originalMessageId,
        replyContent,
        toEmail,
      );

      // Send the message
      await _gmailApi.users.messages.send(message, 'me');

      print('✅ Reply sent successfully');
    } catch (e) {
      print('❌ Error sending reply: $e');
      throw Exception('Failed to send reply: $e');
    }
  }

  Message _createReplyMessage(
    String originalMessageId,
    String replyContent,
    String toEmail,
  ) {
    // Create a proper email message with headers
    final emailLines = [
      'To: $toEmail',
      'Subject: Re: Your email', // Simplified subject for now
      'Content-Type: text/plain; charset=utf-8',
      'Content-Transfer-Encoding: quoted-printable',
      '',
      replyContent,
      '',
      '---',
      'Sent from Email Management App',
    ];

    final email = emailLines.join('\n');

    // Encode the email in base64 URL-safe format
    final encodedEmail = base64Url.encode(utf8.encode(email));

    return Message()..raw = encodedEmail;
  }

  // Alternative method that creates a more proper reply with threading
  Future<void> sendThreadedReply(
    String originalMessageId,
    String replyContent,
    String toEmail,
  ) async {
    try {
      print('📤 Sending threaded reply to: $toEmail');

      // Get the original message to include threading information
      final originalMessage = await _gmailApi.users.messages.get(
        'me',
        originalMessageId,
      );

      final message = _createThreadedReplyMessage(
        originalMessage,
        replyContent,
        toEmail,
      );

      await _gmailApi.users.messages.send(message, 'me');

      print('✅ Threaded reply sent successfully');
    } catch (e) {
      print('❌ Error sending threaded reply: $e');
      throw Exception('Failed to send threaded reply: $e');
    }
  }

  Message _createThreadedReplyMessage(
    Message originalMessage,
    String replyContent,
    String toEmail,
  ) {
    final threadId = originalMessage.threadId;
    final subject = _extractSubjectFromMessage(originalMessage);

    final emailLines = [
      'To: $toEmail',
      'Subject: Re: $subject',
      'In-Reply-To: <${originalMessage.id}@mail.gmail.com>',
      'References: <${originalMessage.id}@mail.gmail.com>',
      'Content-Type: text/plain; charset=utf-8',
      '',
      replyContent,
      '',
      '---',
      'Sent from Email Management App',
    ];

    if (threadId != null) {
      emailLines.insert(2, 'Thread-Id: $threadId');
    }

    final email = emailLines.join('\n');
    final encodedEmail = base64Url.encode(utf8.encode(email));

    final message = Message()..raw = encodedEmail;

    if (threadId != null) {
      message.threadId = threadId;
    }

    return message;
  }

  String _extractSubjectFromMessage(Message message) {
    try {
      final payload = message.payload;
      if (payload?.headers != null) {
        for (var header in payload!.headers!) {
          if (header.name?.toLowerCase() == 'subject') {
            return header.value ?? 'No Subject';
          }
        }
      }
      return 'No Subject';
    } catch (e) {
      return 'No Subject';
    }
  }

  // Added missing method to extract body from MessagePart
  String _extractBodyFromPart(MessagePart part) {
    try {
      // Prefer plain text
      if (part.mimeType == 'text/plain' && part.body?.data != null) {
        return _decodeBase64(part.body!.data!);
      }
      // If HTML, decode and strip tags
      if (part.mimeType == 'text/html' && part.body?.data != null) {
        return _htmlToReadableText(_decodeBase64(part.body!.data!));
      }
      // If multipart, search recursively
      if (part.parts != null) {
        for (var subPart in part.parts!) {
          final content = _extractBodyFromPart(subPart);
          if (content.isNotEmpty) return content;
        }
      }
      return '';
    } catch (e) {
      print('Error extracting body from part: $e');
      return '';
    }
  }

  String _extractBodyFromMessage(Message message) {
    try {
      if (message.payload == null) {
        return message.snippet ?? 'No content available.';
      }

      return _extractBodyFromPart(message.payload!);
    } catch (e) {
      print('Error extracting body from message: $e');
      return message.snippet ?? 'No content available.';
    }
  }
}
