import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';

class ToolsSummaryCard extends StatelessWidget {
  final int translationGenerations;
  final int replyGenerations;
  final int summaryGenerations;

  const ToolsSummaryCard({
    super.key,
    required this.translationGenerations,
    required this.replyGenerations,
    required this.summaryGenerations,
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
              l10n.translationGenerations),
          _buildGenerationRow(
              numberColor, textColor, replyGenerations, l10n.replyGenerations),
          _buildGenerationRow(numberColor, textColor, summaryGenerations,
              l10n.summaryGenerations),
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
