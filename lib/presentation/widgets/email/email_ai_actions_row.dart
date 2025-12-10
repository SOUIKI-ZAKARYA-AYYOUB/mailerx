import 'package:flutter/material.dart';
import 'package:mailerx/presentation/widgets/email/email_action_buttons.dart';
import '../../../l10n/app_localizations.dart';

enum EmailAction { none, summarize, reply }

class EmailAiState {
  final EmailAction activeAction;
  final String selectedLanguage;

  const EmailAiState({
    this.activeAction = EmailAction.none,
    this.selectedLanguage = 'English',
  });
}

class EmailAiActionsRow extends StatelessWidget {
  final EmailAiState state;
  final ValueChanged<EmailAction> onActionSelected;
  final ValueChanged<String> onLanguageSelected;

  const EmailAiActionsRow({
    super.key,
    required this.state,
    required this.onActionSelected,
    required this.onLanguageSelected,
  });

  static const _languages = [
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    const darkPanel = Color(0xFF111827);
    const lightPanel = Color(0xFFF3F4F6);

    String activeLabel;
    switch (state.activeAction) {
      case EmailAction.summarize:
        activeLabel = l10n.actionSummarize;
        break;
      case EmailAction.reply:
        activeLabel = l10n.actionReply;
        break;
      case EmailAction.none:
        activeLabel = '';
        break;
    }

    final panelBg = isDark ? darkPanel : lightPanel;
    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final subtitleColor =
        isDark ? Colors.white70 : const Color(0xFF4B5563); 

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: panelBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.aiAssistant,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.aiPrompt,
            style: TextStyle(
              fontSize: 14,
              color: subtitleColor,
            ),
          ),
          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              buildActionButton(
                context: context,
                label: l10n.actionSummarize,
                activeButton: activeLabel,
                onPressed: () => onActionSelected(EmailAction.summarize),
              ),
              buildActionButton(
                context: context,
                label: l10n.actionReply,
                activeButton: activeLabel,
                onPressed: () => onActionSelected(EmailAction.reply),
              ),

              Container(
                width: 1.3,
                height: 34,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                color: isDark ? Colors.white24 : const Color(0xFF9CA3AF),
              ),

              buildTranslateButton(
                context: context,
                languages: _languages,
                selectedLanguage: state.selectedLanguage,
                onLanguageSelected: onLanguageSelected,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
