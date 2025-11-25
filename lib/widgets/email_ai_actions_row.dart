import 'package:flutter/material.dart';
import 'package:mailerx/bloc/email_detail/email_detail_cubit.dart';
import 'package:mailerx/widgets/email_action_buttons.dart';

class EmailAiActionsRow extends StatelessWidget {
  final EmailDetailState state;
  final ValueChanged<EmailAction> onActionSelected;
  final ValueChanged<String> onLanguageSelected;

  const EmailAiActionsRow({
    super.key,
    required this.state,
    required this.onActionSelected,
    required this.onLanguageSelected,
  });

  static const _languages = [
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
    String activeLabel;
    switch (state.activeAction) {
      case EmailAction.summarize:
        activeLabel = 'Summarize';
        break;
      case EmailAction.reply:
        activeLabel = 'Reply';
        break;
      case EmailAction.none:
      default:
        activeLabel = '';
    }

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'What do you want from AI to do ?',
            style: TextStyle(fontSize: 16, color: Colors.black87),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: IntrinsicHeight(
              child: Row(
                children: [
                  buildActionButton(
                    context: context,
                    label: 'Summarize',
                    activeButton: activeLabel,
                    onPressed: () => onActionSelected(EmailAction.summarize),
                  ),
                  const SizedBox(width: 8),
                  buildActionButton(
                    context: context,
                    label: 'Reply',
                    activeButton: activeLabel,
                    onPressed: () => onActionSelected(EmailAction.reply),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 1.5,
                    color: const Color(0xFF1E2A36),
                    margin: const EdgeInsets.symmetric(vertical: 4),
                  ),
                  const SizedBox(width: 8),
                  buildTranslateButton(
                    languages: _languages,
                    selectedLanguage: state.selectedLanguage,
                    onLanguageSelected: onLanguageSelected,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
