import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../email_provider.dart';
import '../../logic/services/auth_service.dart';
import '../../logic/services/email_service.dart';

class ComposePage extends StatefulWidget {
  const ComposePage({
    super.key,
    this.to,
    this.subject,
    this.body,
    this.replyToId,
    this.forwardOriginalId,
    this.replyAll = false,
  });

  final String? to;
  final String? subject;
  final String? body;
  final String? replyToId;
  final String? forwardOriginalId;
  final bool replyAll;

  @override
  State<ComposePage> createState() => _ComposePageState();
}

class _ComposePageState extends State<ComposePage> {
  final TextEditingController _toController = TextEditingController();
  final TextEditingController _ccController = TextEditingController();
  final TextEditingController _bccController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  final List<EmailAttachment> _attachments = [];
  bool _isSending = false;
  bool _didSend = false;

  String get _pageTitle {
    if (widget.forwardOriginalId != null) return 'Forward';
    if (widget.replyToId != null) return widget.replyAll ? 'Reply all' : 'Reply';
    return 'Compose';
  }

  @override
  void initState() {
    super.initState();
    _toController.text = widget.to ?? '';
    _subjectController.text = widget.subject ?? '';
    _bodyController.text = widget.body ?? '';
  }

  @override
  void dispose() {
    _toController.dispose();
    _ccController.dispose();
    _bccController.dispose();
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  List<String> _splitAddresses(String raw) {
    return raw
        .split(RegExp('[,;]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Future<void> _pickAttachment() async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    final path = file.path;
    if (path == null) return;

    final ext = file.extension ?? '';
    final mime = ext.isNotEmpty ? 'application/$ext' : 'application/octet-stream';

    setState(() {
      _attachments.add(
        EmailAttachment(
          path: path,
          filename: file.name,
          mimeType: mime,
        ),
      );
    });
  }

  Future<void> _saveDraftIfNeeded() async {
    if (_didSend) return;
    final hasContent = _toController.text.trim().isNotEmpty ||
        _subjectController.text.trim().isNotEmpty ||
        _bodyController.text.trim().isNotEmpty ||
        _attachments.isNotEmpty;

    if (!hasContent) return;
    await context.read<EmailProvider>().saveDraft(
          toEmail: _toController.text.trim(),
          cc: _ccController.text.trim(),
          bcc: _bccController.text.trim(),
          subject: _subjectController.text.trim(),
          body: _bodyController.text.trim(),
          attachments: _attachments,
        );
  }

  Future<void> _send() async {
    final to = _splitAddresses(_toController.text);
    final cc = _splitAddresses(_ccController.text);
    final bcc = _splitAddresses(_bccController.text);
    final subject = _subjectController.text.trim();
    final body = _bodyController.text.trim();

    if (to.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one recipient')),
      );
      return;
    }

    final auth = context.read<AuthService>();
    final token = await auth.getAccessToken();
    if (token == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in again to send mail.')),
      );
      return;
    }

    setState(() => _isSending = true);
    try {
      final provider = context.read<EmailProvider>();
      if (widget.forwardOriginalId != null) {
        await provider.forwardEmail(
          originalMessageId: widget.forwardOriginalId!,
          to: to,
          subject: subject,
          body: body,
          attachments: _attachments,
          accessToken: token,
        );
      } else if (widget.replyToId != null) {
        await provider.replyToEmail(
          originalMessageId: widget.replyToId!,
          to: to,
          subject: subject,
          body: body,
          attachments: _attachments,
          accessToken: token,
          replyAll: widget.replyAll,
        );
      } else {
        await provider.sendNewEmail(
          to: to,
          cc: cc,
          bcc: bcc,
          subject: subject,
          body: body,
          attachments: _attachments,
          accessToken: token,
        );
      }
      _didSend = true;
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await _saveDraftIfNeeded();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_pageTitle),
          actions: [
            IconButton(
              icon: const Icon(Icons.attach_file),
              onPressed: _pickAttachment,
            ),
            IconButton(
              icon: _isSending
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              onPressed: _isSending ? null : _send,
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(label: 'To', controller: _toController),
              const SizedBox(height: 10),
              _buildTextField(label: 'Cc', controller: _ccController),
              const SizedBox(height: 10),
              _buildTextField(label: 'Bcc', controller: _bccController),
              const SizedBox(height: 10),
              _buildTextField(
                label: 'Subject',
                controller: _subjectController,
              ),
              const SizedBox(height: 12),
              _buildBodyField(),
              const SizedBox(height: 12),
              _buildAttachments(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        isDense: true,
      ),
    );
  }

  Widget _buildBodyField() {
    return TextField(
      controller: _bodyController,
      maxLines: 10,
      minLines: 6,
      decoration: InputDecoration(
        labelText: 'Message',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        alignLabelWithHint: true,
      ),
    );
  }

  Widget _buildAttachments() {
    if (_attachments.isEmpty) {
      return OutlinedButton.icon(
        icon: const Icon(Icons.attach_file),
        label: const Text('Add attachment'),
        onPressed: _pickAttachment,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutlinedButton.icon(
          icon: const Icon(Icons.attach_file),
          label: const Text('Add attachment'),
          onPressed: _pickAttachment,
        ),
        const SizedBox(height: 8),
        ..._attachments.map(
          (file) => ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.insert_drive_file, size: 20),
            title: Text(
              file.filename,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(file.mimeType),
            trailing: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                setState(() {
                  _attachments.remove(file);
                });
              },
            ),
          ),
        ),
      ],
    );
  }
}
