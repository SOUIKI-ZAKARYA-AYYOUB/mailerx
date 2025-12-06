import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';

class SubscribeCard extends StatelessWidget {
  final VoidCallback onSubscribe;

  const SubscribeCard({
    super.key,
    required this.onSubscribe,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    const goldColor = Color(0xFFFBBF24);
    const blueColor = Color(0xFF3B82F6);

    final textColor = isDark ? Colors.white : const Color(0xFF1E2A36);

    return Column(
      children: [
        Text(
          l10n.subscribeTagline,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: textColor,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: 180,
          child: OutlinedButton.icon(
            onPressed: onSubscribe,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 12),
              backgroundColor:
                  isDark ? goldColor : Colors.transparent,
              side: BorderSide(
                color: isDark ? goldColor : blueColor,
                width: 2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: Icon(
              Icons.workspace_premium,
              color: isDark ? Colors.black : blueColor,
              size: 22,
            ),
            label: Text(
              l10n.subscribeCta,
              style: TextStyle(
                color: isDark ? Colors.black : blueColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
