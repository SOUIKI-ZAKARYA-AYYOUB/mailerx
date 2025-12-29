import 'dart:math';

import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../../email_provider.dart';
import '../../logic/services/auth_service.dart';

class BulkOutreachPage extends StatefulWidget {
  const BulkOutreachPage({super.key});

  @override
  State<BulkOutreachPage> createState() => _BulkOutreachPageState();
}

class _BulkOutreachPageState extends State<BulkOutreachPage> {
  final TextEditingController _sheetUrlController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  final List<String> _headers = [];
  final List<Map<String, String>> _contacts = [];

  bool _isLoadingContacts = false;
  bool _isSending = false;
  double _sendProgress = 0;
  int _sentCount = 0;
  String? _statusMessage;
  String? _importSource;
  List<String> _failedRecipients = [];
  String? _emailColumn;

  void _safeSetState(VoidCallback fn) {
    if (!mounted) return;
    setState(fn);
  }

  @override
  void dispose() {
    _sheetUrlController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _importCsvFile() async {
    _safeSetState(() {
      _statusMessage = null;
      _isLoadingContacts = true;
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.first;
      final content = file.bytes != null
          ? String.fromCharCodes(file.bytes!)
          : '';
      if (content.isEmpty) {
        _safeSetState(() {
          _statusMessage = 'Selected file is empty.';
        });
        return;
      }
      _loadRecipientsFromCsv(content, source: 'CSV (${file.name})');
    } catch (e) {
      _safeSetState(() {
        _statusMessage = 'Failed to load CSV: $e';
      });
    } finally {
      _safeSetState(() {
        _isLoadingContacts = false;
      });
    }
  }

  Future<void> _importSheet() async {
    final url = _sheetUrlController.text.trim();
    if (url.isEmpty) {
      _safeSetState(() {
        _statusMessage = 'Paste a Google Sheet link first.';
      });
      return;
    }

    final sheetId = _extractSheetId(url);
    if (sheetId == null) {
      _safeSetState(() {
        _statusMessage =
            'Unable to parse the sheet ID. Make sure the link matches docs.google.com/spreadsheets/d/...';
      });
      return;
    }

    _safeSetState(() {
      _isLoadingContacts = true;
      _statusMessage = null;
    });

    try {
      final uri = Uri.https(
        'docs.google.com',
        '/spreadsheets/d/$sheetId/export',
        {'format': 'csv', 'gid': _extractGid(url) ?? '0'},
      );
      final response = await http.get(uri);
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      _loadRecipientsFromCsv(response.body, source: 'Google Sheet');
    } catch (e) {
      _safeSetState(() {
        _statusMessage = 'Failed to load sheet: $e';
      });
    } finally {
      _safeSetState(() {
        _isLoadingContacts = false;
      });
    }
  }

  void _loadRecipientsFromCsv(String rawData, {required String source}) {
    final cleanedData = rawData.replaceAll('\u0000', '');
    final rows = const CsvToListConverter(
      eol: '\n',
      shouldParseNumbers: false,
      fieldDelimiter: ',',
    ).convert(cleanedData);

    if (rows.isEmpty) {
      throw Exception('CSV does not contain any rows.');
    }

    final headerRow = rows.first
        .map((value) => (value ?? '').toString().trim())
        .where((header) => header.isNotEmpty)
        .toList();

    if (headerRow.isEmpty) {
      throw Exception('CSV missing a header row with column names.');
    }

    final emailColumn = headerRow.firstWhere(
      (entry) => entry.toLowerCase() == 'email',
      orElse: () => '',
    );

    if (emailColumn.isEmpty) {
      throw Exception('CSV must contain a column named Email.');
    }

    final List<Map<String, String>> parsed = [];
    for (final row in rows.skip(1)) {
      final entry = <String, String>{};
      for (var i = 0; i < headerRow.length; i++) {
        final columnValue = i < row.length ? row[i] : '';
        entry[headerRow[i]] = (columnValue ?? '').toString().trim();
      }
      if (entry.values.every((value) => value.isEmpty)) continue;
      final recipient = _valueForKey(entry, emailColumn);
      if (recipient == null || recipient.isEmpty) continue;
      parsed.add(entry);
    }

    if (parsed.isEmpty) {
      throw Exception('No rows with a valid email address were found.');
    }

    _safeSetState(() {
      _headers
        ..clear()
        ..addAll(headerRow);
      _contacts
        ..clear()
        ..addAll(parsed);
      _emailColumn = emailColumn;
      _importSource = source;
      _failedRecipients.clear();
      _sentCount = 0;
      _sendProgress = 0;
      _statusMessage = 'Loaded ${parsed.length} recipients from $source.';
    });
  }

  String? _extractSheetId(String url) {
    final match = RegExp(r'/spreadsheets/d/([^/]+)').firstMatch(url);
    return match?.group(1);
  }

  String? _extractGid(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.queryParameters['gid'];
    } catch (_) {
      return null;
    }
  }

  String? _valueForKey(Map<String, String> row, String key) {
    for (final entry in row.entries) {
      if (entry.key.toLowerCase() == key.toLowerCase()) {
        return entry.value;
      }
    }
    return null;
  }

  String _applyTemplate(String template, Map<String, String> row) {
    return template.replaceAllMapped(RegExp(r'{{\s*([^}]+)\s*}}'), (match) {
      final key = match.group(1);
      if (key == null || key.trim().isEmpty) return '';
      return _valueForKey(row, key.trim()) ?? '';
    });
  }

  Future<void> _sendBulkEmails() async {
    if (_contacts.isEmpty) {
      _safeSetState(() {
        _statusMessage = 'Add recipients before sending.';
      });
      return;
    }

    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();

    if (subject.isEmpty || message.isEmpty) {
      _safeSetState(() {
        _statusMessage = 'Subject and message are required.';
      });
      return;
    }

    final auth = context.read<AuthService>();
    final token = await auth.getAccessToken();
    if (token == null) {
      _safeSetState(() {
        _statusMessage = 'Sign in again to send messages.';
      });
      return;
    }

    final provider = context.read<EmailProvider>();
    _safeSetState(() {
      _isSending = true;
      _sentCount = 0;
      _sendProgress = 0;
      _failedRecipients.clear();
      _statusMessage = null;
    });

    for (var index = 0; index < _contacts.length; index++) {
      final row = _contacts[index];
      final email = _valueForKey(row, _emailColumn ?? 'Email');
      if (email == null || email.isEmpty) {
        _failedRecipients.add('Row ${index + 2}: missing email');
        continue;
      }

      final personalizedSubject = _applyTemplate(subject, row);
      final personalizedMessage = _applyTemplate(message, row);

      try {
        await provider.sendNewEmail(
          to: [email],
          subject: personalizedSubject,
          body: personalizedMessage,
          accessToken: token,
        );
        if (!mounted) return;
        _safeSetState(() {
          _sentCount += 1;
          _sendProgress = _sentCount / _contacts.length;
        });
      } catch (e) {
        _failedRecipients.add('$email: ${e.toString()}');
      }
    }

    if (!mounted) return;
    _safeSetState(() {
      _isSending = false;
      _statusMessage = _buildStatusMessage();
    });

    if (!mounted) return;
    if (_failedRecipients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Outreach campaign sent successfully.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Sent $_sentCount/${_contacts.length}. ${_failedRecipients.length} failed.',
          ),
        ),
      );
    }
  }

  String? _buildStatusMessage() {
    if (_failedRecipients.isEmpty) {
      return 'Sent $_sentCount of ${_contacts.length} recipients.';
    }
    return 'Sent $_sentCount/${_contacts.length}. ${_failedRecipients.length} failed.';
  }

  @override
  Widget build(BuildContext context) {
    final sampleRecipient = _contacts.isNotEmpty ? _contacts.first : null;
    final previewSubject = sampleRecipient != null
        ? _applyTemplate(_subjectController.text.trim(), sampleRecipient)
        : _subjectController.text.trim();
    final previewBody = sampleRecipient != null
        ? _applyTemplate(_messageController.text.trim(), sampleRecipient)
        : _messageController.text.trim();

    return Scaffold(
      appBar: AppBar(title: const Text('Bulk Outreach')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Import recipients',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoadingContacts ? null : _importCsvFile,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Upload CSV'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _sheetUrlController,
                    decoration: InputDecoration(
                      labelText: 'Google Sheet link',
                      hintText: 'docs.google.com/spreadsheets/d/...',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: 'Import from sheet',
                        icon: const Icon(Icons.cloud_download),
                        onPressed: _isLoadingContacts ? null : _importSheet,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Share the sheet with link access or publish it so CSV export works.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (_importSource != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'Loaded recipients from $_importSource.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            if (_isLoadingContacts)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: LinearProgressIndicator(),
              ),
            if (_headers.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Available placeholders',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _headers
                    .map((header) => Chip(label: Text('{{${header}}}')))
                    .toList(),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _subjectController,
              decoration: const InputDecoration(
                labelText: 'Subject',
                border: OutlineInputBorder(),
                helperText: 'Use {{column}} placeholders (e.g., {{Full Name}})',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _messageController,
              maxLines: 8,
              decoration: const InputDecoration(
                labelText: 'Message',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
                helperText:
                    'Personalize with {{variables}}. Write a friendly outreach message.',
              ),
            ),
            const SizedBox(height: 16),
            Text('Preview', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Subject: $previewSubject',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      previewBody,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (sampleRecipient != null && _emailColumn != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          'Preview recipient: ${_valueForKey(sampleRecipient, _emailColumn!) ?? 'multiple'}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isSending ? null : _sendBulkEmails,
                    icon: _isSending
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.campaign_outlined),
                    label: Text(
                      _isSending ? 'Sending...' : 'Send customized outreach',
                    ),
                  ),
                ),
              ],
            ),
            if (_isSending || _statusMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinearProgressIndicator(
                      value: _isSending ? _sendProgress : null,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _statusMessage ?? '',
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
              ),
            if (_contacts.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Recipients (${_contacts.length})',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 200,
                child: ListView.separated(
                  itemCount: min(5, _contacts.length),
                  itemBuilder: (context, index) {
                    final row = _contacts[index];
                    final email =
                        _valueForKey(row, _emailColumn ?? 'Email') ?? '—';
                    final subtitle = row.entries
                        .where((entry) => entry.key.toLowerCase() != 'email')
                        .map((entry) => '${entry.key}: ${entry.value}')
                        .take(2)
                        .join(' • ');
                    return ListTile(
                      dense: true,
                      title: Text(email),
                      subtitle: subtitle.isEmpty ? null : Text(subtitle),
                    );
                  },
                  separatorBuilder: (_, __) => const Divider(height: 1),
                ),
              ),
              if (_contacts.length > 5)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    '${_contacts.length - 5} more recipients...',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
            if (_failedRecipients.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Failed deliveries',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              ..._failedRecipients
                  .take(3)
                  .map(
                    (failure) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        failure,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              if (_failedRecipients.length > 3)
                Text(
                  '+${_failedRecipients.length - 3} more',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ],
        ),
      ),
    );
  }
}
