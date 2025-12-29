import 'package:flutter/material.dart';
import 'package:mailerx/email_provider.dart';
import 'package:mailerx/data/models/email_model.dart';
import 'package:mailerx/logic/services/auth_service.dart';
import 'package:mailerx/presentation/widgets/email/email_action_buttons.dart';
import 'package:mailerx/presentation/widgets/header/header_widget.dart';
import 'package:provider/provider.dart';
import 'compose_page.dart';
import '../../logic/cubits/user/user_cubit.dart';
import '../../logic/cubits/user/user_state.dart';
import '../../data/repositories/user_repository.dart';
import '../../l10n/app_localizations.dart';

class EmailDetailPage extends StatefulWidget {
  final EmailModel email;

  const EmailDetailPage({super.key, required this.email});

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
  bool _isLoadingThread = false;
  List<Map<String, dynamic>> _threadMessages = [];
  final TextEditingController _replyController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Map<String, String>> languages = [
    {"name": "Kabyle (Algeria)", "code": "kab"},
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

  AppLocalizations get l10n => AppLocalizations.of(context);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadEmailBody();
      _loadThreadMessages();
    });
  }

  @override
  void dispose() {
    _replyController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadEmailBody() async {
    final provider = context.read<EmailProvider>();
    final auth = context.read<AuthService>();
    setState(() => _isLoadingBody = true);
    try {
      final token = await auth.getAccessToken();
      final body = await provider.loadEmailBody(
        widget.email.id,
        accessToken: token,
      );
      setState(() {
        _emailBody = _cleanBody(body ?? widget.email.snippet);
        _isLoadingBody = false;
      });
    } catch (e) {
      setState(() => _isLoadingBody = false);
    }
  }

  Future<void> _loadThreadMessages() async {
    if (widget.email.threadId.isEmpty) return;
    setState(() => _isLoadingThread = true);
    try {
      final token = await context.read<AuthService>().getAccessToken();
      if (token == null) return;
      final messages = await context
          .read<EmailProvider>()
          .loadThread(widget.email.threadId, accessToken: token);
      setState(() {
        _threadMessages = messages;
      });
    } finally {
      if (mounted) {
        setState(() => _isLoadingThread = false);
      }
    }
  }

  Future<void> _runAIAction(
    Future<String> Function() action,
    String label,
  ) async {
    final l10n = AppLocalizations.of(context);
    final userCubit = context.read<UserCubit>();
    final auth = context.read<AuthService>();
    final email = auth.email;
    if (email == null || email.isEmpty) {
      setState(() {
        _aiResult = l10n.signInFailed;
      });
      return;
    }
    final name = auth.displayName ?? 'User';
    // Always ensure user is loaded/created before usage checks.
    await userCubit.loadOrCreate(name: name, email: email);
    final AiTool tool =
        (label == l10n.actionTranslate || label == l10n.actionTranslateSummary)
        ? AiTool.translate
        : label == l10n.actionReply
        ? AiTool.reply
        : AiTool.summarize;

    // Block if over limit
    if (!userCubit.canUseAI(tool)) {
      setState(() {
        _aiResult = l10n.upgradeToContinue;
      });
      return;
    }

    setState(() {
      activeButton = label;
      _isRunningAction = true;
      _aiResult = null;
    });

    try {
      final result = await action();
      await userCubit.incrementUsage(tool);
      setState(() {
        _aiResult = result;
        if (label == l10n.actionSummarize) {
          _summaryText = result;
          _translatedSummary = null;
        }
        if (label == l10n.actionTranslateSummary) {
          _translatedSummary = result;
        }
        if (label == l10n.actionReply) {
          _replyController.text = result;
        }
      });
    } catch (e) {
      final message = e.toString().contains('limit_exceeded')
          ? l10n.aiLimit
          : l10n.aiFailed(label, e.toString());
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
        .replaceAll(
          RegExp(
            r'<style[^>]*>.*?</style>',
            caseSensitive: false,
            dotAll: true,
          ),
          '',
        )
        .replaceAll(
          RegExp(
            r'<script[^>]*>.*?</script>',
            caseSensitive: false,
            dotAll: true,
          ),
          '',
        )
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

  String? _extractEmailAddress(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    final match = RegExp('[\\w.+-]+@[\\w.-]+\\.[\\w-]+').firstMatch(raw);
    return match?.group(0);
  }

  Future<void> _sendReply() async {
    final content = _replyController.text.trim();
    if (content.isEmpty) return;
    final provider = context.read<EmailProvider>();
    final auth = context.read<AuthService>();
    final toEmail =
        _extractEmailAddress(widget.email.senderEmail) ??
        _extractEmailAddress(widget.email.sender) ??
        widget.email.senderEmail.trim();

    if (toEmail.isEmpty ||
        !toEmail.contains('@') ||
        toEmail.toLowerCase() == 'unknown@example.com' ||
        toEmail.toLowerCase().endsWith('@example.com')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.failedToSend('Recipient email address not found')),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSending = true);
    try {
      final token = await auth.getAccessToken();
      if (token == null) {
        throw Exception('Please sign in again to send replies.');
      }
      await provider.sendReply(
        widget.email.id,
        content,
        toEmail: toEmail,
        accessToken: token,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.replySent), backgroundColor: Colors.green),
      );
      _replyController.clear();
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.failedToSend(e.toString())),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }

  void _openComposeReply({bool replyAll = false, bool forward = false}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ComposePage(
          to: widget.email.senderEmail,
          subject: forward
              ? 'Fwd: ${widget.email.subject}'
              : 'Re: ${widget.email.subject}',
          body: _emailBody ?? widget.email.snippet,
          replyToId: forward ? null : widget.email.id,
          forwardOriginalId: forward ? widget.email.id : null,
          replyAll: replyAll,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final userState = context.watch<UserCubit>().state;
    int? remaining;
    int? aiLimit;
    int? aiUsed;
    int? remainingTranslate;
    int? remainingReply;
    int? remainingSummary;
    if (userState is UserLoaded) {
      remaining = userState.remainingAi;
      aiLimit = userState.user.aiLimit;
      aiUsed = userState.user.aiUsed;
      remainingTranslate = userState.remainingTranslate;
      remainingReply = userState.remainingReply;
      remainingSummary = userState.remainingSummary;
    }
    return Scaffold(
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
                    if (remaining != null && aiLimit != null) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.aiAssistant,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '$remaining / $aiLimit ${l10n.remainingAiRequests}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (remainingTranslate != null &&
                          remainingReply != null &&
                          remainingSummary != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'T:$remainingTranslate  R:$remainingReply  S:$remainingSummary',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                'Used: $aiUsed',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            icon: const Icon(Icons.reply_outlined, size: 18),
                            label: Text(l10n.actionReply),
                            onPressed: () => _openComposeReply(),
                          ),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.reply_all_outlined, size: 18),
                            label: const Text('Reply all'),
                            onPressed: () => _openComposeReply(replyAll: true),
                          ),
                          OutlinedButton.icon(
                            icon: const Icon(Icons.forward_to_inbox_outlined, size: 18),
                            label: const Text('Forward'),
                            onPressed: () => _openComposeReply(forward: true),
                          ),
                        ],
                      ),
                    ),
                    _buildThreadSection(),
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

  Widget _buildThreadSection() {
    if (widget.email.threadId.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: _isLoadingThread
          ? Row(
              children: const [
                SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Text('Loading conversation...'),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Conversation',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 8),
                if (_threadMessages.isEmpty)
                  const Text(
                    'No other messages in this thread yet.',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  )
                else
                  ..._threadMessages.take(6).map(
                    (msg) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        msg['from'] ?? 'Unknown sender',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            msg['subject'] ?? 'No subject',
                            style: const TextStyle(fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            msg['snippet'] ?? '',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      trailing: Text(
                        msg['date'] ?? '',
                        style:
                            const TextStyle(fontSize: 11, color: Colors.grey),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _buildAIActionsSection() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    const darkPanel = Color(0xFF111827); // near-dark background
    const lightPanel = Colors.white;
    const goldColor = Color(0xFFFBBF24);

    final panelBg = isDark ? darkPanel : lightPanel;

    final titleColor = isDark ? Colors.white : const Color(0xFF1E2A36);
    final subtitleColor = isDark ? Colors.white70 : Colors.black87;
    final iconBg = isDark
        ? Colors.white.withOpacity(0.08)
        : const Color(0xFF1E2A36).withOpacity(0.08);
    final iconColor = isDark ? goldColor : const Color(0xFF1E2A36);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: panelBg,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.35)
                : Colors.black.withOpacity(0.05),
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
                  color: iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.auto_awesome, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.aiAssistant,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: titleColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.aiPrompt,
            style: TextStyle(
              fontSize: 14,
              color: subtitleColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              buildActionButton(
                context: context,
                label: l10n.actionSummarize,
                activeButton: activeButton,
                onPressed: _isRunningAction || _emailBody == null
                    ? null
                    : () => _runAIAction(
                        () => context.read<EmailProvider>().summarizeEmail(
                          widget.email.subject,
                          _emailBody!,
                        ),
                        l10n.actionSummarize,
                      ),
              ),
              buildActionButton(
                context: context,
                label: l10n.actionTranslate,
                activeButton: activeButton,
                onPressed: _isRunningAction || _emailBody == null
                    ? null
                    : () => _runAIAction(
                        () => context.read<EmailProvider>().translateEmail(
                          _emailBody!,
                          selectedLanguage,
                        ),
                        l10n.actionTranslate,
                      ),
              ),
              if (_summaryText != null)
                buildActionButton(
                  context: context,
                  label: l10n.actionTranslateSummary,
                  activeButton: activeButton,
                  onPressed: _isRunningAction
                      ? null
                      : () => _runAIAction(
                          () => context.read<EmailProvider>().translateEmail(
                            _summaryText!,
                            selectedLanguage,
                          ),
                          l10n.actionTranslateSummary,
                        ),
                ),
              buildActionButton(
                context: context,
                label: l10n.actionReply,
                activeButton: activeButton,
                onPressed: _isRunningAction || _emailBody == null
                    ? null
                    : () => _runAIAction(
                        () => context.read<EmailProvider>().generateReply(
                          widget.email.subject,
                          _emailBody!,
                        ),
                        l10n.actionReply,
                      ),
              ),
              buildTranslateButton(
                context: context,
                languages: languages,
                selectedLanguage: selectedLanguage,
                onLanguageSelected: (lang) {
                  setState(() => selectedLanguage = lang);
                },
              ),
            ],
          ),

          if (_isRunningAction ||
              _aiResult != null ||
              _summaryText != null ||
              _translatedSummary != null) ...[
            const SizedBox(height: 16),
            Divider(
              height: 1,
              color: isDark ? Colors.white24 : const Color(0xFFE5E7EB),
            ),
            const SizedBox(height: 16),
            _buildAIResultBox(isDark),
          ],

          if (_replyController.text.isNotEmpty) ...[
            const SizedBox(height: 16),
            Divider(
              height: 1,
              color: isDark ? Colors.white24 : const Color(0xFFE5E7EB),
            ),
            const SizedBox(height: 16),
            _buildReplyEditor(isDark),
          ],
        ],
      ),
    );
  }

  Widget _buildAIResultBox(bool isDark) {
    const goldColor = Color(0xFFFBBF24);

    final bgColor = isDark ? const Color(0xFF020617) : const Color(0xFFF2F6FA);

    final borderColor = isDark
        ? Colors.white.withOpacity(0.12)
        : const Color(0xFF1E2A36).withOpacity(0.1);

    final mainTextColor = isDark ? Colors.white : Colors.black87;
    final labelColor = isDark ? Colors.white : const Color(0xFF1E2A36);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: _isRunningAction
          ? Column(
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(
                    isDark ? goldColor : const Color(0xFF1E2A36),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.processing,
                  style: TextStyle(
                    color: mainTextColor.withOpacity(0.7),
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
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: labelColor,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    _aiResult!,
                    style: TextStyle(
                      color: mainTextColor,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ],
                if (_summaryText != null && _aiResult == null) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.summarize,
                        color: isDark ? goldColor : const Color(0xFF1E2A36),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.summary,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: labelColor,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    _summaryText!,
                    style: TextStyle(
                      color: mainTextColor,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ],
                if (_translatedSummary != null) ...[
                  const SizedBox(height: 16),
                  Divider(
                    height: 1,
                    color: isDark ? Colors.white24 : const Color(0xFFE5E7EB),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.translate,
                        color: isDark ? goldColor : const Color(0xFF1E2A36),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.translatedSummary(selectedLanguage),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: labelColor,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SelectableText(
                    _translatedSummary!,
                    style: TextStyle(
                      color: mainTextColor,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _buildReplyEditor(bool isDark) {
    const goldColor = Color(0xFFFBBF24);

    final bgColor = isDark ? const Color(0xFF020617) : Colors.white;
    final borderColor = isDark
        ? Colors.white.withOpacity(0.18)
        : const Color(0xFF1E2A36);
    final labelColor = isDark ? Colors.white : const Color(0xFF1E2A36);
    final textColor = isDark ? Colors.white : Colors.black87;
    final hintColor = isDark ? Colors.white.withOpacity(0.5) : Colors.black38;
    final fillColor = isDark
        ? const Color(0xFF020617)
        : const Color(0xFFFAFBFC);

    final cancelColor = isDark ? Colors.white70 : Colors.black54;

    final sendBg = isDark ? goldColor : const Color(0xFF1E2A36);
    final sendFg = isDark ? Colors.black : Colors.white;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: borderColor, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.edit, color: labelColor, size: 18),
              const SizedBox(width: 8),
              Text(
                l10n.editReply,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: labelColor,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _replyController,
            maxLines: 8,
            style: TextStyle(fontSize: 14, height: 1.6, color: textColor),
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: borderColor.withOpacity(0.5)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: borderColor.withOpacity(0.5)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: isDark ? goldColor : const Color(0xFF1E2A36),
                  width: 2,
                ),
              ),
              hintText: l10n.replyHint,
              hintStyle: TextStyle(color: hintColor),
              contentPadding: const EdgeInsets.all(12),
              filled: true,
              fillColor: fillColor,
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
                child: Text(l10n.cancel, style: TextStyle(color: cancelColor)),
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
                label: Text(_isSending ? l10n.sending : l10n.sendReply),
                style: ElevatedButton.styleFrom(
                  backgroundColor: sendBg,
                  foregroundColor: sendFg,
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
                    Text(
                      "${l10n.subjectLabel} ",
                      style: const TextStyle(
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
                    const Icon(Icons.schedule, size: 14, color: Colors.white54),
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

          Container(
            constraints: const BoxConstraints(minHeight: 200, maxHeight: 500),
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
                          style: TextStyle(color: Colors.white70, fontSize: 14),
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
