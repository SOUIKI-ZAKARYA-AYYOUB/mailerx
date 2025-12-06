import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';

class ToolsSummaryCard extends StatelessWidget {
  final int translationGenerations;
  final int replyGenerations;
  final int summaryGenerations;
  final int aiLimit;
  final int aiUsed;
  final int remaining;
  final int translateUsed;
  final int replyUsed;
  final int summaryUsed;

  const ToolsSummaryCard({
    super.key,
    required this.translationGenerations,
    required this.replyGenerations,
    required this.summaryGenerations,
    required this.aiLimit,
    required this.aiUsed,
    required this.remaining,
    required this.translateUsed,
    required this.replyUsed,
    required this.summaryUsed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = isDark
        ? const Color(0xFF111827)
        : const Color(0xFFE5E7EB);

    final titleColor = isDark ? Colors.white : const Color(0xFF111827);
    final textColor = isDark ? Colors.white : const Color(0xFF111827);

    const goldColor = Color(0xFFFBBF24);
    const lightNumberColor = Color(0xFF3B82F6);
    final numberColor = isDark ? goldColor : lightNumberColor;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.toolsSummary,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: titleColor,
            ),
          ),
          const SizedBox(height: 12),
          _buildGenerationRow(numberColor, textColor, translationGenerations,
              '${l10n.translationGenerations} ($translateUsed/$translationGenerations)'),
          _buildGenerationRow(
              numberColor,
              textColor,
              replyGenerations,
              '${l10n.replyGenerations} ($replyUsed/$replyGenerations)'),
          _buildGenerationRow(numberColor, textColor, summaryGenerations,
              '${l10n.summaryGenerations} ($summaryUsed/$summaryGenerations)'),
          const SizedBox(height: 12),
          Divider(color: titleColor.withOpacity(0.2)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${l10n.aiAssistant} usage',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
              Text(
                '$aiUsed / $aiLimit',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: numberColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: aiLimit == 0 ? 0 : (aiUsed / aiLimit).clamp(0.0, 1.0),
            backgroundColor: textColor.withOpacity(0.1),
            color: numberColor,
            minHeight: 6,
          ),
          const SizedBox(height: 6),
          Text(
            '${remaining} ${l10n.remainingAiRequests}',
            style: TextStyle(
              fontSize: 12,
              color: textColor.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenerationRow(
    Color numberColor,
    Color textColor,
    int value,
    String label,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            value.toString(),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: numberColor,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
