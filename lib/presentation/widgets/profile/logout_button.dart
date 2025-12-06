import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';

class LogoutButton extends StatelessWidget {
  final VoidCallback onLogout;
  final bool isLoading;

  const LogoutButton({
    super.key,
    required this.onLogout,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    const goldColor = Color(0xFFFBBF24);
    const darkBg = Color(0xFF1E2A36);

    final backgroundColor = isDark ? goldColor : darkBg;
    final textColor = isDark ? Colors.black : Colors.white;

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : onLogout,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: isLoading
            ? SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(textColor),
                ),
              )
            : Icon(Icons.logout, color: textColor, size: 32),
        label: Text(
          isLoading ? l10n.loggingOut : l10n.logout,
          style: TextStyle(
            color: textColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
