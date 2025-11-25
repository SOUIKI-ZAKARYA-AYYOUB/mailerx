import 'package:flutter/material.dart';
import 'package:mailerx/email_provider.dart';
import 'package:mailerx/models/email_model.dart';
import 'package:mailerx/services/auth_service.dart';
import 'package:mailerx/widgets/email_action_buttons.dart';
import 'package:mailerx/widgets/header_widget.dart';
import 'package:provider/provider.dart';

class EmailDetailPage extends StatefulWidget {
  final EmailModel email;

  const EmailDetailPage({
    super.key,
    required this.email,
  });

  @override
  State<EmailDetailPage> createState() => _EmailDetailPageState();
}

class _EmailDetailPageState extends State<EmailDetailPage> {
  String selectedLanguage = "English";
  String activeButton = "";
  String? _emailBody;
  String? _aiResult;
  String? _summaryText;
  String? _translatedSummary;
  bool _isLoadingBody = true;
  bool _isRunningAction = false;
  bool _isSending = false;
  final TextEditingController _replyController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, String>> languages = [
    {"name": "English", "code": "en"},
    {"name": "Spanish", "code": "es"},
    {"name": "French", "code": "fr"},
    {"name": "German", "code": "de"},
    {"name": "Arabic", "code": "ar"},
    {"name": "Chinese", "code": "zh"},
    {"name": "Japanese", "code": "ja"},
    {"name": "Portuguese", "code": "pt"},
    {"name": "Russian", "code": "ru"},
    {"name": "Italian", "code": "it"},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadEmailBody();
    });
  }

  @override
  void dispose() {
    _replyController.dispose();
    _scrollController.dispose();
    context.read<EmailProvider>().clearActiveBody();
    super.dispose();
  }

  Future<void> _loadEmailBody() async {
    final provider = context.read<EmailProvider>();
    final auth = context.read<AuthService>();
    setState(() => _isLoadingBody = true);
    await provider.loadEmailBody(widget.email.id, auth);
    setState(() {
      _emailBody = _cleanBody(provider.activeEmailBody ?? widget.email.snippet);
      _isLoadingBody = false;
    });
  }

  Future<void> _runAIAction(Future<String> Function() action, String label) async {
    setState(() {
      activeButton = label;
      _isRunningAction = true;
      _aiResult = null;
    });

    try {
      final result = await action();
      setState(() {
        _aiResult = result;
        if (label == "Summarize") {
          _summaryText = result;
          _translatedSummary = null;
        }
        if (label == "Translate Summary") {
          _translatedSummary = result;
        }
        if (label == "Reply") {
          _replyController.text = result;
        }
      });
    } catch (e) {
      final message = e.toString().contains('limit_exceeded')
          ? 'AI limit reached. Please upgrade your plan.'
          : 'Failed to run $label: $e';
      setState(() => _aiResult = message);
    } finally {
      setState(() => _isRunningAction = false);
    }
  }

  String _cleanBody(String raw) {
    var cleaned = raw
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<p[^>]*>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<div[^>]*>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</div>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<style[^>]*>.*?</style>', caseSensitive: false, dotAll: true), '')
        .replaceAll(RegExp(r'<script[^>]*>.*?</script>', caseSensitive: false, dotAll: true), '')
        .replaceAll(RegExp(r'<[^>]+>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");

    cleaned = cleaned
        .replaceAll(RegExp(r'\n{3,}'), '\n\n')
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .trim();
    return cleaned;
  }

  Future<void> _sendReply() async {
    final content = _replyController.text.trim();
    if (content.isEmpty) return;
    final provider = context.read<EmailProvider>();
    final auth = context.read<AuthService>();

    setState(() => _isSending = true);
    try {
      await provider.sendReply(widget.email.id, content, widget.email.senderEmail, auth);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reply sent successfully'),
          backgroundColor: Colors.green,
        ),
      );
      _replyController.clear();
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to send: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            buildHeader(context: context, showBackArrow: true),
            
            // Main scrollable content
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // AI Actions Section
                    _buildAIActionsSection(),
                    
                    const SizedBox(height: 16),
                    
                    // Email Content Section
                    _buildEmailContentSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIActionsSection() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2A36).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Color(0xFF1E2A36),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  "AI Assistant",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E2A36),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            "What do you want AI to do?",
            style: TextStyle(
              fontSize: 14,
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          
          // Action Buttons
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              buildActionButton(
                context: context,
                label: "Summarize",
                activeButton: activeButton,
                onPressed: _isRunningAction || _emailBody == null
                    ? null
                    : () => _runAIAction(
                                  () => context
                                      .read<EmailProvider>()
                                      .summarizeEmail(_emailBody!, context.read<AuthService>()),
                                  "Summarize",
                                ),
                      ),
                      buildActionButton(
                context: context,
                label: "Translate",
                activeButton: activeButton,
                onPressed: _isRunningAction || _emailBody == null
                    ? null
                    : () => _runAIAction(
                                  () => context
                                      .read<EmailProvider>()
                                      .translateEmail(_emailBody!, selectedLanguage, context.read<AuthService>()),
                                  "Translate",
                                ),
                      ),
              if (_summaryText != null)
                buildActionButton(
                  context: context,
                  label: "Translate Summary",
                  activeButton: activeButton,
                  onPressed: _isRunningAction
                      ? null
                      : () => _runAIAction(
                                    () => context.read<EmailProvider>().translateEmail(
                                          _summaryText!,
                                          selectedLanguage,
                                          context.read<AuthService>(),
                                        ),
                                    "Translate Summary",
                                  ),
                        ),
              buildActionButton(
                context: context,
                label: "Reply",
                activeButton: activeButton,
                onPressed: _isRunningAction || _emailBody == null
                    ? null
                    : () => _runAIAction(
                                  () => context
                                      .read<EmailProvider>()
                                      .generateReply(_emailBody!, widget.email.sender, context.read<AuthService>()),
                                  "Reply",
                                ),
              ),
              buildTranslateButton(
                languages: languages,
                selectedLanguage: selectedLanguage,
                onLanguageSelected: (lang) {
                  setState(() => selectedLanguage = lang);
                },
              ),
            ],
          ),
          
          // AI Results Display
          if (_isRunningAction || _aiResult != null || _summaryText != null || _translatedSummary != null) ...[
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFE5E7EB)),
            const SizedBox(height: 16),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F6FA),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF1E2A36).withOpacity(0.1),
                  width: 1,
                ),
              ),
              child: _isRunningAction
                  ? const Column(
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation(Color(0xFF1E2A36)),
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Processing...',
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_aiResult != null) ...[
                          Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                activeButton,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E2A36),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SelectableText(
                            _aiResult!,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              height: 1.6,
                            ),
                          ),
                        ],
                        if (_summaryText != null && _aiResult == null) ...[
                          const Row(
                            children: [
                              Icon(
                                Icons.summarize,
                                color: Color(0xFF1E2A36),
                                size: 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Summary',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E2A36),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SelectableText(
                            _summaryText!,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              height: 1.6,
                            ),
                          ),
                        ],
                        if (_translatedSummary != null) ...[
                          const SizedBox(height: 16),
                          const Divider(height: 1, color: Color(0xFFE5E7EB)),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(
                                Icons.translate,
                                color: Color(0xFF1E2A36),
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Translated Summary ($selectedLanguage)',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E2A36),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SelectableText(
                            _translatedSummary!,
                            style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 14,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
          
          // Reply Editor
          if (_replyController.text.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFE5E7EB)),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: const Color(0xFF1E2A36),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.edit,
                        color: Color(0xFF1E2A36),
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Edit Your Reply',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E2A36),
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _replyController,
                    maxLines: 8,
                    style: const TextStyle(fontSize: 14, height: 1.6),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: const BorderSide(
                          color: Color(0xFF1E2A36),
                          width: 2,
                        ),
                      ),
                      hintText: 'Adjust your reply before sending...',
                      hintStyle: const TextStyle(color: Colors.black38),
                      contentPadding: const EdgeInsets.all(12),
                      filled: true,
                      fillColor: const Color(0xFFFAFBFC),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: _isSending
                            ? null
                            : () {
                                setState(() {
                                  _replyController.clear();
                                });
                              },
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: Colors.black54),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: _isSending ? null : _sendReply,
                        icon: _isSending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send, size: 18),
                        label: Text(_isSending ? 'Sending...' : 'Send Reply'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E2A36),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmailContentSection() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2A36),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Email Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.white,
                      child: Text(
                        widget.email.sender.isNotEmpty
                            ? widget.email.sender[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E2A36),
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.email.sender,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.email.senderEmail,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.language,
                            size: 14,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            selectedLanguage,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(color: Colors.white24, height: 1),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Subject: ",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        widget.email.subject,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule,
                      size: 14,
                      color: Colors.white54,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      widget.email.fullFormattedDate,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(color: Colors.white24, height: 1),
              ],
            ),
          ),
          
          // Email Body
          Container(
            constraints: const BoxConstraints(
              minHeight: 200,
              maxHeight: 500,
            ),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: _isLoadingBody
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Loading email content...',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: SelectableText(
                      _emailBody ?? 'No message content',
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.7,
                        color: Colors.white,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
